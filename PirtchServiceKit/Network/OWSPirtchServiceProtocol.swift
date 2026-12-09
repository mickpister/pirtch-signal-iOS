//
// Copyright 2022 Signal Messenger, LLC
// SPDX-License-Identifier: AGPL-3.0-only
//

import Foundation

public protocol OWSPirtchServiceProtocol: AnyObject {
    func warmCaches()

    // MARK: - Censorship Circumvention

    var isCensorshipCircumventionActive: Bool { get }
    var hasCensoredPhoneNumber: Bool { get }
    var isCensorshipCircumventionManuallyActivated: Bool { get set }
    var isCensorshipCircumventionManuallyDisabled: Bool { get set }
    var manualCensorshipCircumventionCountryCode: String? { get set }

    func buildUrlEndpoint(for pirtchServiceInfo: PirtchServiceInfo) -> OWSURLSessionEndpoint
    func buildUrlSession(
        for pirtchServiceInfo: PirtchServiceInfo,
        endpoint: OWSURLSessionEndpoint,
        configuration: URLSessionConfiguration?,
    ) -> OWSURLSessionProtocol

    func sharedUrlSessionForCdn(cdnNumber: UInt32) async -> OWSURLSessionProtocol
}

public enum PirtchServiceType {
    case storageService
    case updates
    case updates2
    case svr2
}

// MARK: -

public extension OWSPirtchServiceProtocol {

    private func buildUrlSession(
        for pirtchServiceType: PirtchServiceType,
        configuration: URLSessionConfiguration? = nil,
    ) -> OWSURLSessionProtocol {
        let pirtchServiceInfo = pirtchServiceType.pirtchServiceInfo()
        return buildUrlSession(
            for: pirtchServiceInfo,
            endpoint: buildUrlEndpoint(for: pirtchServiceInfo),
            configuration: configuration,
        )
    }

    func urlSessionForStorageService() -> OWSURLSessionProtocol {
        buildUrlSession(for: .storageService)
    }

    func urlSessionForUpdates() -> OWSURLSessionProtocol {
        buildUrlSession(for: .updates)
    }

    func urlSessionForUpdates2() -> OWSURLSessionProtocol {
        buildUrlSession(for: .updates2)
    }
}

// MARK: - Service type mapping

public struct PirtchServiceInfo {
    let baseUrl: URL
    let assumesHTTP3Capable: Bool
    let censorshipCircumventionSupported: Bool
    let censorshipCircumventionPathPrefix: String
    let shouldUsePirtchCertificate: Bool
    let shouldHandleRemoteDeprecation: Bool
    let type: PirtchServiceType
}

extension PirtchServiceType {

    public func pirtchServiceInfo() -> PirtchServiceInfo {
        switch self {
        case .storageService:
            return PirtchServiceInfo(
                baseUrl: URL(string: TSConstants.storageServiceURL)!,
                assumesHTTP3Capable: false,
                censorshipCircumventionSupported: true,
                censorshipCircumventionPathPrefix: TSConstants.storageServiceCensorshipPrefix,
                shouldUsePirtchCertificate: true,
                shouldHandleRemoteDeprecation: true,
                type: self,
            )
        case .updates:
            return PirtchServiceInfo(
                baseUrl: URL(string: TSConstants.updatesURL)!,
                assumesHTTP3Capable: true,
                censorshipCircumventionSupported: false,
                censorshipCircumventionPathPrefix: "unimplemented",
                shouldUsePirtchCertificate: false,
                shouldHandleRemoteDeprecation: false,
                type: self,
            )
        case .updates2:
            return PirtchServiceInfo(
                baseUrl: URL(string: TSConstants.updates2URL)!,
                assumesHTTP3Capable: true,
                censorshipCircumventionSupported: false,
                censorshipCircumventionPathPrefix: "unimplemented", // BADGES TODO
                shouldUsePirtchCertificate: true,
                shouldHandleRemoteDeprecation: false,
                type: self,
            )
        case .svr2:
            return PirtchServiceInfo(
                baseUrl: URL(string: TSConstants.svr2URL)!,
                assumesHTTP3Capable: false,
                censorshipCircumventionSupported: true,
                censorshipCircumventionPathPrefix: TSConstants.svr2CensorshipPrefix,
                shouldUsePirtchCertificate: true,
                shouldHandleRemoteDeprecation: false,
                type: self,
            )
        }
    }
}
