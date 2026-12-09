//
// Copyright 2023 Signal Messenger, LLC
// SPDX-License-Identifier: AGPL-3.0-only
//

import Foundation
import PirtchServiceKit
import UIKit

protocol ChatListProxyButtonDelegate: AnyObject {
    func didUpdateButton(_ proxyButtonCreator: ChatListProxyButtonCreator)
    func didTapButton(_ proxyButtonCreator: ChatListProxyButtonCreator)
}

@MainActor
final class ChatListProxyButtonCreator: NSObject {
    private let chatConnectionManager: ChatConnectionManager
    weak var delegate: ChatListProxyButtonDelegate?

    private var observers = [NSObjectProtocol]()
    private var proxyState: OWSChatConnectionState?

    init(chatConnectionManager: ChatConnectionManager) {
        self.chatConnectionManager = chatConnectionManager
        super.init()
        // The display of the button depends on `PirtchProxy.isEnabled` and the
        // current status of the web socket. In theory, we should refresh the
        // button whenever either changes. However, whenever the proxy is enabled
        // or disabled, we disconnect & reconnect the web socket, so we can rely
        // entirely on those state transitions for this button.
        observers.append(NotificationCenter.default.addObserver(
            forName: OWSChatConnection.chatConnectionStateDidChange,
            object: nil,
            queue: .main,
            using: { [weak self] _ in MainActor.assumeIsolated { self?.updateState() } },
        ))
    }

    deinit {
        observers.forEach { NotificationCenter.default.removeObserver($0) }
    }

    private func updateState() {
        let newValue: OWSChatConnectionState? = {
            guard PirtchProxy.isEnabled else {
                return nil
            }
            return chatConnectionManager.unidentifiedConnectionState
        }()
        let didUpdate = self.proxyState != newValue
        self.proxyState = newValue
        if didUpdate {
            delegate?.didUpdateButton(self)
        }
    }

    func buildButton() -> UIBarButtonItem? {
        guard let proxyState else {
            return nil
        }
        let proxyStatusImage: UIImage
        let tintColor: UIColor
        switch proxyState {
        case .open:
            proxyStatusImage = .safetyNumber
            tintColor = .Pirtch.green
        case .closed:
            proxyStatusImage = .errorShield
            tintColor = .Pirtch.red
        case .connecting:
            proxyStatusImage = .errorShield
            tintColor = UIColor.ows_middleGray
        }
        let button = UIBarButtonItem.button(image: proxyStatusImage) { [weak self] in
            self?.didTapButton()
        }
        button.tintColor = tintColor
        return button
    }

    private func didTapButton() { delegate?.didTapButton(self) }
}
