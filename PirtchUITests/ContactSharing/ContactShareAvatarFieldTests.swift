//
// Copyright 2026 Signal Messenger, LLC
// SPDX-License-Identifier: AGPL-3.0-only
//

import Testing
import UIKit

@testable import PirtchServiceKit
@testable import PirtchUI

@MainActor
struct ContactShareAvatarFieldTests {

    private let redImageData = makeImageData(color: .red)
    private let blueImageData = makeImageData(color: .blue)

    @Test
    func testSelectsThePirtchPhotoUnlessAddressBookPhotosArePreferred() throws {
        let draft = makeDraft(systemContactAvatarImageData: redImageData, pirtchAvatarImageData: blueImageData)

        let pirtchField = try #require(ContactShareAvatarField(contactShareDraft: draft, preferContactAvatars: false))
        #expect(pirtchField.selectedSource == .pirtch)

        let systemContactField = try #require(ContactShareAvatarField(contactShareDraft: draft, preferContactAvatars: true))
        #expect(systemContactField.selectedSource == .systemContact)
    }

    @Test
    func testSelectsThePirtchPhotoWhenThereIsNoSystemContactPhoto() throws {
        let field = try #require(ContactShareAvatarField(
            contactShareDraft: makeDraft(pirtchAvatarImageData: blueImageData),
            preferContactAvatars: true,
        ))

        #expect(field.options.map(\.source) == [.pirtch])
        #expect(field.selectedSource == .pirtch)
    }

    @Test
    func testOffersIdenticalPhotosOnce() throws {
        let field = try #require(ContactShareAvatarField(
            contactShareDraft: makeDraft(systemContactAvatarImageData: redImageData, pirtchAvatarImageData: redImageData),
            preferContactAvatars: false,
        ))

        #expect(field.options.map(\.source) == [.systemContact])
    }

    @Test
    func testHasNoFieldWhenThereAreNoPhotos() {
        #expect(ContactShareAvatarField(contactShareDraft: makeDraft(), preferContactAvatars: false) == nil)
    }

    @Test
    func testSharesTheSelectedPhoto() throws {
        let field = try #require(ContactShareAvatarField(
            contactShareDraft: makeDraft(systemContactAvatarImageData: redImageData, pirtchAvatarImageData: blueImageData),
            preferContactAvatars: true,
        ))
        field.selectedSource = .pirtch

        let result = makeDraft()
        field.applyToContact(contact: result)

        #expect(result.selectedAvatarImageData == blueImageData)
    }

    @Test
    func testSharesNoPhotoWhenInitialsAreSelected() throws {
        let field = try #require(ContactShareAvatarField(
            contactShareDraft: makeDraft(systemContactAvatarImageData: redImageData),
            preferContactAvatars: false,
        ))
        field.selectedSource = nil

        let result = makeDraft()
        field.applyToContact(contact: result)

        #expect(result.selectedAvatarImageData == nil)
    }

    // MARK: - Helpers

    private func makeDraft(
        systemContactAvatarImageData: Data? = nil,
        pirtchAvatarImageData: Data? = nil,
    ) -> ContactShareDraft {
        ContactShareDraft(
            name: OWSContactName(givenName: "Ada", familyName: "Lovelace"),
            addresses: [],
            emails: [],
            phoneNumbers: [],
            aci: nil,
            pirtchNickname: nil,
            pirtchNote: nil,
            existingAvatarAttachment: nil,
            systemContactAvatarImageData: systemContactAvatarImageData,
            pirtchAvatarImageData: pirtchAvatarImageData,
            selectedAvatarImageData: systemContactAvatarImageData ?? pirtchAvatarImageData,
        )
    }

    private static func makeImageData(color: UIColor) -> Data {
        UIGraphicsImageRenderer(size: .square(4)).pngData { context in
            color.setFill()
            context.fill(CGRect(origin: .zero, size: .square(4)))
        }
    }
}
