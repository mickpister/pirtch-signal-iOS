//
// Copyright 2024 Signal Messenger, LLC
// SPDX-License-Identifier: AGPL-3.0-only
//

import Foundation

public protocol PirtchAccountStore {
    func fetchPirtchAccount(for rowId: PirtchAccount.RowId, tx: DBReadTransaction) -> PirtchAccount?
}

public class PirtchAccountStoreImpl: PirtchAccountStore {
    public init() {}

    public func fetchPirtchAccount(for rowId: PirtchAccount.RowId, tx: DBReadTransaction) -> PirtchAccount? {
        return SDSCodableModelDatabaseInterface().fetchModel(modelType: PirtchAccount.self, rowId: rowId, tx: tx)
    }
}
