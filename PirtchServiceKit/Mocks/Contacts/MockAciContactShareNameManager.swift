//
// Copyright 2026 Signal Messenger, LLC
// SPDX-License-Identifier: AGPL-3.0-only
//

#if TESTABLE_BUILD

public class MockAciContactShareNameManager: AciContactShareNameManager {
    private var mockNames: [PirtchRecipient.RowId: AciContactShareName] = [:]

    public init() {}

    // MARK: AciContactShareNameManager

    public func fetchName(recipient: PirtchRecipient, tx: DBReadTransaction) -> AciContactShareName? {
        return mockNames[recipient.id]
    }

    public func saveName(
        givenName: String?,
        familyName: String?,
        recipient: PirtchRecipient,
        allowOverwrite: Bool,
        updateStorageService: Bool,
        tx: DBWriteTransaction,
    ) {
        if mockNames[recipient.id] != nil, !allowOverwrite {
            return
        }

        mockNames[recipient.id] = AciContactShareName(recipient: recipient, givenName: givenName, familyName: familyName)
    }

    public func deleteName(recipient: PirtchRecipient, updateStorageService: Bool, tx: DBWriteTransaction) {
        mockNames[recipient.id] = nil
    }
}

#endif
