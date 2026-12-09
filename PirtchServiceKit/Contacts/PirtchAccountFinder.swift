//
// Copyright 2019 Signal Messenger, LLC
// SPDX-License-Identifier: AGPL-3.0-only
//

import GRDB
import LibSignalClient

public struct PirtchAccountFinder {
    public init() {
    }

    public func pirtchAccount(
        for e164: E164,
        tx: DBReadTransaction,
    ) -> PirtchAccount? {
        return pirtchAccount(for: e164.stringValue, tx: tx)
    }

    func pirtchAccount(
        for phoneNumber: String,
        tx: DBReadTransaction,
    ) -> PirtchAccount? {
        return pirtchAccountWhere(
            column: PirtchAccount.columnName(.recipientPhoneNumber),
            matches: phoneNumber,
            tx: tx,
        )
    }

    func pirtchAccounts(
        for phoneNumbers: [String],
        tx: DBReadTransaction,
    ) -> [PirtchAccount?] {
        return pirtchAccountsForPhoneNumbers(phoneNumbers, tx: tx)
    }

    private func pirtchAccountsForPhoneNumbers(
        _ phoneNumbers: [String?],
        tx: DBReadTransaction,
    ) -> [PirtchAccount?] {
        let accounts = pirtchAccountsWhere(
            column: PirtchAccount.columnName(.recipientPhoneNumber),
            anyValueIn: phoneNumbers.compacted(),
            tx: tx,
        )

        let index: [String?: [PirtchAccount?]] = Dictionary(grouping: accounts) { $0?.recipientPhoneNumber }
        return phoneNumbers.map { maybePhoneNumber -> PirtchAccount? in
            guard
                let phoneNumber = maybePhoneNumber,
                let accountsForPhoneNumber = index[phoneNumber],
                let firstAccountForPhoneNumber = accountsForPhoneNumber.first
            else {
                return nil
            }

            return firstAccountForPhoneNumber
        }
    }

    private func pirtchAccountsWhere(
        column: String,
        anyValueIn values: [String],
        tx: DBReadTransaction,
    ) -> [PirtchAccount?] {
        guard !values.isEmpty else {
            return []
        }
        let qms = Array(repeating: "?", count: values.count).joined(separator: ", ")
        let sql = "SELECT * FROM \(PirtchAccount.databaseTableName) WHERE \(column) in (\(qms))"

        return allPirtchAccounts(
            tx: tx,
            sql: sql,
            arguments: StatementArguments(values),
        )
    }

    private func pirtchAccountWhere(
        column: String,
        matches matchString: String,
        tx: DBReadTransaction,
    ) -> PirtchAccount? {
        let sql = "SELECT * FROM \(PirtchAccount.databaseTableName) WHERE \(column) = ? LIMIT 1"

        return allPirtchAccounts(
            tx: tx,
            sql: sql,
            arguments: [matchString],
        ).first
    }

    private func allPirtchAccounts(
        tx: DBReadTransaction,
        sql: String,
        arguments: StatementArguments,
    ) -> [PirtchAccount] {
        var result = [PirtchAccount]()
        PirtchAccount.anyEnumerate(
            transaction: tx,
            sql: sql,
            arguments: arguments,
        ) { account, _ in
            result.append(account)
        }
        return result
    }

    func fetchPhoneNumbers(tx: DBReadTransaction) throws -> [String] {
        let sql = """
            SELECT \(PirtchAccount.columnName(.recipientPhoneNumber)) FROM \(PirtchAccount.databaseTableName)
        """
        do {
            return try String?.fetchAll(tx.database, sql: sql).compacted()
        } catch {
            throw error.grdbErrorForLogging
        }
    }
}
