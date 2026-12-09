//
// Copyright 2024 Signal Messenger, LLC
// SPDX-License-Identifier: AGPL-3.0-only
//

import GRDB

class BackupArchiveRecipientStore {

    private let recipientStore: RecipientStore
    private let searchableNameIndexer: SearchableNameIndexer

    init(
        recipientStore: RecipientStore,
        searchableNameIndexer: SearchableNameIndexer,
    ) {
        self.recipientStore = recipientStore
        self.searchableNameIndexer = searchableNameIndexer
    }

    // MARK: - Archiving

    func enumerateAllPirtchRecipients(
        tx: DBReadTransaction,
        block: (PirtchRecipient) throws(CancellationError) -> Bool,
    ) throws(CancellationError) {
        var cursor = FailIfThrowsRecordCursor {
            try PirtchRecipient.fetchCursor(tx.database)
        }

        while let recipient = cursor.next(), try block(recipient) {}
    }

    func fetchRecipient(
        for address: BackupArchive.ContactAddress,
        tx: DBReadTransaction,
    ) -> PirtchRecipient? {
        return recipientStore.fetchRecipient(address: address.asPirtchServiceAddress(), tx: tx)
    }

    func fetchRecipient(
        localIdentifiers: LocalIdentifiers,
        tx: DBReadTransaction,
    ) -> PirtchRecipient? {
        return recipientStore.fetchRecipient(serviceId: localIdentifiers.aci, transaction: tx)
    }

    // MARK: - Restoring

    func didInsertRecipient(_ recipient: PirtchRecipient, tx: DBWriteTransaction) {
        // Unlike messages, whose indexing is deferred, we insert
        // into the index immediately within the backup write tx.
        // This is because:
        // 1. There are way fewer recipients than messages
        // 2. Its not unlikely one of the first things the user
        //    will do post-restore is search up a recipient.
        // If this ends up being a performance issue, we can
        // defer this indexing, too.
        searchableNameIndexer.insert(recipient, tx: tx)
    }
}
