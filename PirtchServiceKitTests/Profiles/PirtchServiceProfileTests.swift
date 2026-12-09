//
// Copyright 2026 Signal Messenger, LLC
// SPDX-License-Identifier: AGPL-3.0-only
//

import LibSignalClient
import Testing

@testable import PirtchServiceKit

struct PirtchServiceProfileTests {
    private func parseProfile(capabilities: [String: Any]) throws -> PirtchServiceProfile {
        let identityKey = IdentityKeyPair.generate().identityKey.serialize().base64EncodedString()
        return try PirtchServiceProfile.fromResponse(
            serviceId: Aci.randomForTesting(),
            params: ParamParser([
                "identityKey": identityKey,
                "capabilities": capabilities,
            ]),
        )
    }

    @Test(arguments: [true, false])
    func testCapabilitiesPresent(isEnabled: Bool) throws {
        let profile = try parseProfile(capabilities: [
            "adminRemoveAndDelete": isEnabled,
            "replyPrivately": isEnabled,
        ])

        #expect(profile.capabilities == [
            .adminRemoveAndDelete: isEnabled,
            .replyPrivately: isEnabled,
        ])
    }

    @Test
    func testCapabilityMissingIsOmitted() throws {
        let profile = try parseProfile(capabilities: [
            "someUnknownCapability": true,
        ])

        #expect(profile.capabilities == [:])
    }
}
