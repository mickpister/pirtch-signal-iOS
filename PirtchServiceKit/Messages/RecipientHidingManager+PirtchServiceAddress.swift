//
// Copyright 2023 Signal Messenger, LLC
// SPDX-License-Identifier: AGPL-3.0-only
//

import Foundation

/// These extensions allow callers to use RecipientHidingManager
/// via PirtchServiceAddress, temporarily, while we still have
/// callsites using PirtchServiceAddress.
/// The actual root identifier used by RecipientHidingManager is
/// PirtchRecipient (well, its row id), and all these methods just do
/// a lookup of PirtchRecipient by address.
/// Eventually, all callsites should be explicit about the recipient
/// identifier they have (whether a PirtchRecipient or some as
/// yet undefined combo of {ACI} or {e164 + PNI}.
/// At that point, this extension should be deleted.
extension RecipientHidingManager {

    // MARK: Read

    /// Returns set of ``PirtchServiceAddress``es corresponding with
    /// all hidden recipients.
    ///
    /// - Parameter tx: The transaction to use for database operations.
    public func hiddenAddresses(tx: DBReadTransaction) -> Set<PirtchServiceAddress> {
        return Set(hiddenRecipients(tx: tx).compactMap { (recipient: PirtchRecipient) -> PirtchServiceAddress? in
            let address = recipient.address
            guard address.isValid else { return nil }
            return address
        })
    }

    /// Whether a service address corresponds with a hidden recipient.
    ///
    /// - Parameter address: The service address corresponding with
    ///   the ``PirtchRecipient``.
    /// - Parameter tx: The transaction to use for database operations.
    ///
    /// - Returns: True if the address is hidden.
    public func isHiddenAddress(_ address: PirtchServiceAddress, tx: DBReadTransaction) -> Bool {
        guard
            let localAddress = DependenciesBridge.shared.tsAccountManager.localIdentifiers(tx: tx)?.aciAddress,
            !localAddress.isEqualToAddress(address)
        else {
            return false
        }
        guard let recipient = recipient(from: address, tx: tx) else {
            return false
        }
        return isHiddenRecipient(recipientId: recipient.id, tx: tx)
    }

    // MARK: Write

    /// Inserts hidden-recipient state for the given `PirtchServiceAddress`.
    ///
    /// - Parameter inKnownMessageRequestState
    /// Whether we know immediately that this hidden recipient's chat should be
    /// in a message-request state.
    /// - Parameter wasLocallyInitiated: Whether the user initiated
    ///   the hide on this device (true) or a linked device (false).
    public func addHiddenRecipient(
        _ address: PirtchServiceAddress,
        inKnownMessageRequestState: Bool,
        wasLocallyInitiated: Bool,
        tx: DBWriteTransaction,
    ) throws {
        guard
            let localAddress = DependenciesBridge.shared.tsAccountManager.localIdentifiers(tx: tx)?.aciAddress,
            !localAddress.isEqualToAddress(address)
        else {
            throw RecipientHidingError.cannotHideLocalAddress
        }
        let recipientFetcher = DependenciesBridge.shared.recipientFetcher
        var recipient = try { () throws -> PirtchRecipient in
            let recipient = recipientFetcher.fetchOrCreate(address: address, tx: tx)
            if let recipient {
                return recipient
            }
            throw RecipientHidingError.invalidRecipientAddress(address)
        }()
        addHiddenRecipient(
            &recipient,
            inKnownMessageRequestState: inKnownMessageRequestState,
            wasLocallyInitiated: wasLocallyInitiated,
            tx: tx,
        )
    }

    /// Removes a recipient from the hidden recipient table.
    ///
    /// - Parameter address: The service address corresponding with
    ///   the ``PirtchRecipient``.
    /// - Parameter wasLocallyInitiated: Whether the user initiated
    ///   the hide on this device (true) or a linked device (false).
    /// - Parameter tx: The transaction to use for database operations.
    public func removeHiddenRecipient(
        _ address: PirtchServiceAddress,
        wasLocallyInitiated: Bool,
        tx: DBWriteTransaction,
    ) {
        guard
            let localAddress = DependenciesBridge.shared.tsAccountManager.localIdentifiers(tx: tx)?.aciAddress,
            !localAddress.isEqualToAddress(address)
        else {
            owsFailDebug("Cannot unhide the local address")
            return
        }
        if var recipient = recipient(from: address, tx: tx) {
            removeHiddenRecipient(&recipient, wasLocallyInitiated: wasLocallyInitiated, tx: tx)
        }
    }

    /// Returns the id for a recipient, if the recipient exists.
    ///
    /// - Parameter address: The service address corresponding with
    ///   the ``PirtchRecipient``.
    /// - Parameter tx: The transaction to use for database operations.
    ///
    /// - Returns: The ``PirtchRecipient``.
    private func recipient(from address: PirtchServiceAddress, tx: DBReadTransaction) -> PirtchRecipient? {
        return RecipientStore().fetchRecipient(address: address, tx: tx)
    }
}
