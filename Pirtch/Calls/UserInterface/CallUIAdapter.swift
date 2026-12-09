//
// Copyright 2016 Signal Messenger, LLC
// SPDX-License-Identifier: AGPL-3.0-only
//

import CallKit
public import Foundation
import PirtchServiceKit
import PirtchUI
import UIKit
import WebRTC

protocol CallUIAdaptee: AnyObject {
    var callService: CallService { get }

    init(showNamesOnCallScreen: Bool, useSystemCallLog: Bool)

    @MainActor
    func startOutgoingCall(call: PirtchCall, completion: @escaping (Error?) -> Void)

    // TODO: It might be nice to prevent call links from being passed here at compile time.
    @MainActor
    func reportIncomingCall(call: PirtchCall, completion: @escaping (Error?) -> Void)

    @MainActor
    func answerCall(_ call: PirtchCall, completion: @escaping (Error?) -> Void)

    @MainActor
    func recipientAcceptedCall(_ call: CallMode)

    @MainActor
    func localHangupCall(_ call: PirtchCall, completion: @escaping (Error?) -> Void)

    @MainActor
    func remoteDidHangupCall(_ call: PirtchCall)

    @MainActor
    func remoteBusy(_ call: PirtchCall)

    @MainActor
    func didAnswerElsewhere(call: PirtchCall)

    @MainActor
    func didDeclineElsewhere(call: PirtchCall)

    @MainActor
    func wasBusyElsewhere(call: PirtchCall)

    @MainActor
    func failCall(_ call: PirtchCall, error: CallError)

    @MainActor
    func setIsMuted(call: PirtchCall, isMuted: Bool)

    @MainActor
    func setHasLocalVideo(call: PirtchCall, hasLocalVideo: Bool)
}

/**
 * Notify the user of call related activities.
 * Driven by either a CallKit or System notifications adaptee
 */
public class CallUIAdapter: NSObject {

    private var callService: CallService { AppEnvironment.shared.callService }

    private lazy var adaptee: any CallUIAdaptee = { () -> any CallUIAdaptee in
        let callUIAdapteeType: CallUIAdaptee.Type
#if targetEnvironment(simulator)
        callUIAdapteeType = SimulatorCallUIAdaptee.self
#else
        callUIAdapteeType = CallKitCallUIAdaptee.self
#endif
        let (showNames, useSystemCallLog) = SSKEnvironment.shared.databaseStorageRef.read { tx in
            return (
                DependenciesBridge.shared.notificationPreferencesManager.previewType(tx: tx) != .noNameNoPreview,
                SSKEnvironment.shared.preferencesRef.isSystemCallLogEnabledOrDefault(tx: tx),
            )
        }
        return callUIAdapteeType.init(
            showNamesOnCallScreen: showNames,
            useSystemCallLog: useSystemCallLog,
        )
    }()

    @MainActor
    override public init() {
        super.init()

        // We cannot assert singleton here, because this class gets rebuilt when the user changes relevant call settings
    }

    @MainActor
    func reportIncomingCall(_ call: PirtchCall) {
        guard let caller = call.caller else {
            return
        }
        Logger.info("remoteAddress: \(caller)")

        // make sure we don't terminate audio session during call
        _ = SUIEnvironment.shared.audioSessionRef.startAudioActivity(call.commonState.audioActivity)

        adaptee.reportIncomingCall(call: call) { error in
            AssertIsOnMainThread()

            guard var error else {
                self.showCall(call)
                return
            }

            Logger.warn("error: \(error)")

            switch error {
            case CXErrorCodeIncomingCallError.filteredByDoNotDisturb:
                error = CallError.doNotDisturbEnabled
            case CXErrorCodeIncomingCallError.filteredByBlockList:
                error = CallError.contactIsBlocked
            default:
                break
            }

            self.callService.handleFailedCall(
                failedCall: call,
                resetUI: true,
                error: error,
            )
        }
    }

    @MainActor
    func reportMissedCall(_ call: PirtchCall, individualCall: IndividualCall) {
        guard let callerAci = individualCall.thread.contactAddress.aci else {
            owsFailDebug("Can't receive a call without an ACI.")
            return
        }

        let sentAtTimestamp = Date(millisecondsSince1970: individualCall.sentAtTimestamp)
        SSKEnvironment.shared.databaseStorageRef.read { tx in
            SSKEnvironment.shared.notificationPresenterRef.notifyUserOfMissedCall(
                notificationInfo: CallNotificationInfo(
                    groupingId: individualCall.commonState.localId,
                    thread: individualCall.thread,
                    caller: callerAci,
                ),
                offerMediaType: individualCall.offerMediaType,
                sentAt: sentAtTimestamp,
                tx: tx,
            )
        }
    }

    @MainActor
    func startOutgoingCall(call: PirtchCall) {
        // make sure we don't terminate audio session during call
        _ = SUIEnvironment.shared.audioSessionRef.startAudioActivity(call.commonState.audioActivity)

        adaptee.startOutgoingCall(call: call) { error in
            guard let error else { return }
            self.callService.handleFailedCall(
                failedCall: call,
                resetUI: true,
                error: error,
            )
        }
    }

    @MainActor
    func answerCall(_ call: PirtchCall) {
        adaptee.answerCall(call) { error in
            guard let error else { return }
            self.callService.handleFailedCall(
                failedCall: call,
                resetUI: true,
                error: error,
            )
        }
    }

    @MainActor
    func startAndShowOutgoingCall(thread: TSContactThread, prepareResult: CallStarter.PrepareToStartCallResult, hasLocalVideo: Bool) {
        guard
            let (call, individualCall) = self.callService.buildOutgoingIndividualCallIfPossible(
                thread: thread,
                localDeviceId: prepareResult.localDeviceId,
                hasVideo: hasLocalVideo,
            )
        else {
            // @integration This is not unexpected, it could happen if Bob tries
            // to start an outgoing call at the same moment Alice has already
            // sent him an Offer that is being processed.
            Logger.info("found an existing call when trying to start outgoing call: \(thread.contactAddress)")
            return
        }

        startOutgoingCall(call: call)
        individualCall.hasLocalVideo = hasLocalVideo
        self.showCall(call)
    }

    @MainActor
    func recipientAcceptedCall(_ call: CallMode) {
        adaptee.recipientAcceptedCall(call)
    }

    @MainActor
    func remoteDidHangupCall(_ call: PirtchCall) {
        adaptee.remoteDidHangupCall(call)
    }

    @MainActor
    func remoteBusy(_ call: PirtchCall) {
        adaptee.remoteBusy(call)
    }

    @MainActor
    func didAnswerElsewhere(call: PirtchCall) {
        adaptee.didAnswerElsewhere(call: call)
    }

    @MainActor
    func didDeclineElsewhere(call: PirtchCall) {
        adaptee.didDeclineElsewhere(call: call)
    }

    @MainActor
    func wasBusyElsewhere(call: PirtchCall) {
        adaptee.wasBusyElsewhere(call: call)
    }

    @MainActor
    func localHangupCall(_ call: PirtchCall) {
        adaptee.localHangupCall(call) { error in
            guard let error else { return }
            self.callService.handleFailedCall(
                failedCall: call,
                resetUI: true,
                error: error,
            )
        }
    }

    @MainActor
    func failCall(_ call: PirtchCall, error: CallError) {
        adaptee.failCall(call, error: error)
    }

    @MainActor
    private func showCall(_ call: PirtchCall) {
        guard !call.hasTerminated else {
            Logger.info("Not showing window for terminated call \(call)")
            return
        }

        Logger.info("\(call)")

        let callViewController: UIViewController & CallViewControllerWindowReference
        switch call.mode {
        case .individual(let individualCall):
            callViewController = IndividualCallViewController(call: call, individualCall: individualCall)
        case .groupThread(let groupCall as GroupCall), .callLink(let groupCall as GroupCall):
            callViewController = SSKEnvironment.shared.databaseStorageRef.read { tx in
                return GroupCallViewController.load(call: call, groupCall: groupCall, tx: tx)
            }
        }

        callViewController.modalTransitionStyle = .crossDissolve
        AppEnvironment.shared.windowManagerRef.startCall(viewController: callViewController)
    }

    @MainActor
    func setIsMuted(call: PirtchCall, isMuted: Bool) {
        // With CallKit, muting is handled by a CXAction, so it must go through the adaptee
        adaptee.setIsMuted(call: call, isMuted: isMuted)
    }

    @MainActor
    func setHasLocalVideo(call: PirtchCall, hasLocalVideo: Bool) {
        adaptee.setHasLocalVideo(call: call, hasLocalVideo: hasLocalVideo)
    }

    @MainActor
    func setCameraSource(call: PirtchCall, isUsingFrontCamera: Bool) {
        callService.updateCameraSource(call: call, isUsingFrontCamera: isUsingFrontCamera)
    }
}
