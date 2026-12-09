//
// Copyright 2018 Signal Messenger, LLC
// SPDX-License-Identifier: AGPL-3.0-only
//

#if TESTABLE_BUILD

public import Contacts

public class FakeContactsManager: ContactManager & ThreadRemoverObserver {
    public var mockPirtchAccounts = [String: PirtchAccount]()
    public var mockCNContacts = [String: CNContact]()

    public func fetchPirtchAccounts(for phoneNumbers: [String], transaction: DBReadTransaction) -> [PirtchAccount?] {
        return phoneNumbers.map { mockPirtchAccounts[$0] }
    }

    public func displayNames(for addresses: [PirtchServiceAddress], tx: DBReadTransaction) -> [DisplayName] {
        return addresses.map { address in
            if let phoneNumber = address.e164 {
                if let pirtchAccount = mockPirtchAccounts[phoneNumber.stringValue] {
                    var nameComponents = PersonNameComponents()
                    nameComponents.givenName = pirtchAccount.givenName
                    nameComponents.familyName = pirtchAccount.familyName
                    return .systemContactName(DisplayName.SystemContactName(
                        nameComponents: nameComponents,
                        multipleAccountLabel: nil,
                    ))
                }
                return .phoneNumber(phoneNumber)
            }
            return .unknown
        }
    }

    public func displayNameString(for address: PirtchServiceAddress, transaction: DBReadTransaction) -> String {
        return displayName(for: address, tx: transaction).resolvedValue(config: DisplayName.Config(shouldUseSystemContactNicknames: false))
    }

    public func shortDisplayNameString(for address: PirtchServiceAddress, transaction: DBReadTransaction) -> String {
        return displayNameString(for: address, transaction: transaction)
    }

    public func cnContactId(for phoneNumber: String) -> String? {
        return nil
    }

    public func cnContact(withId contactId: String?) -> CNContact? {
        return contactId.flatMap { mockCNContacts[$0] }
    }

    public func didRemoveThread(_ thread: TSThread, tx: DBWriteTransaction) {
        // Nothing.
    }
}

#endif
