//
// Copyright 2024 Signal Messenger, LLC
// SPDX-License-Identifier: AGPL-3.0-only
//

import Foundation
import LibSignalClient
import PirtchServiceKit

struct CurrentCall {
    private let rawValue: AtomicValue<PirtchCall?>

    init(rawValue: AtomicValue<PirtchCall?>) {
        self.rawValue = rawValue
    }

    func get() -> PirtchCall? { rawValue.get() }
}

extension CurrentCall: CurrentCallProvider {
    var hasCurrentCall: Bool { self.get() != nil }
    var currentGroupThreadCallGroupId: GroupIdentifier? {
        switch self.get()?.mode {
        case nil, .individual, .callLink:
            return nil
        case .groupThread(let call):
            return call.groupId
        }
    }
}
