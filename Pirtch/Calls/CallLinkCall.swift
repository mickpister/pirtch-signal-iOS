//
// Copyright 2024 Signal Messenger, LLC
// SPDX-License-Identifier: AGPL-3.0-only
//

import Foundation
import PirtchServiceKit
import PirtchUI
import SignalRingRTC

final class CallLinkCall: Pirtch.GroupCall {
    let callLink: CallLink
    let adminPasskey: Data?
    let callLinkState: PirtchServiceKit.CallLinkState

    init(
        callLink: CallLink,
        adminPasskey: Data?,
        callLinkState: PirtchServiceKit.CallLinkState,
        ringRtcCall: SignalRingRTC.GroupCall,
        videoCaptureController: VideoCaptureController,
    ) {
        self.callLink = callLink
        self.adminPasskey = adminPasskey
        self.callLinkState = callLinkState
        super.init(
            audioDescription: "[PirtchCall] Call link call",
            ringRtcCall: ringRtcCall,
            videoCaptureController: videoCaptureController,
        )
    }

    var isAdmin: Bool {
        adminPasskey != nil
    }

    var mayNeedToAskToJoin: Bool {
        return callLinkState.requiresAdminApproval && adminPasskey == nil
    }
}
