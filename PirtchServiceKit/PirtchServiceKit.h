//
// Copyright 2022 Signal Messenger, LLC
// SPDX-License-Identifier: AGPL-3.0-only
//

#import <Foundation/Foundation.h>

//! Project version number for PirtchServiceKit.
FOUNDATION_EXPORT double PirtchServiceKitVersionNumber;

//! Project version string for PirtchServiceKit.
FOUNDATION_EXPORT const unsigned char PirtchServiceKitVersionString[];

#import <PirtchServiceKit/BaseModel.h>
#import <PirtchServiceKit/DebuggerUtils.h>
#import <PirtchServiceKit/OWSAddToContactsOfferMessage.h>
#import <PirtchServiceKit/OWSAddToProfileWhitelistOfferMessage.h>
#import <PirtchServiceKit/OWSArchivedPaymentMessage.h>
#import <PirtchServiceKit/OWSAsserts.h>
#import <PirtchServiceKit/OWSDisappearingConfigurationUpdateInfoMessage.h>
#import <PirtchServiceKit/OWSGroupCallMessage.h>
#import <PirtchServiceKit/OWSIncomingArchivedPaymentMessage.h>
#import <PirtchServiceKit/OWSIncomingPaymentMessage.h>
#import <PirtchServiceKit/OWSLogs.h>
#import <PirtchServiceKit/OWSOutgoingArchivedPaymentMessage.h>
#import <PirtchServiceKit/OWSOutgoingPaymentMessage.h>
#import <PirtchServiceKit/OWSPaymentMessage.h>
#import <PirtchServiceKit/OWSReadTracking.h>
#import <PirtchServiceKit/OWSRecoverableDecryptionPlaceholder.h>
#import <PirtchServiceKit/OWSUnknownContactBlockOfferMessage.h>
#import <PirtchServiceKit/OWSUnknownProtocolVersionMessage.h>
#import <PirtchServiceKit/OWSVerificationState.h>
#import <PirtchServiceKit/OWSVerificationStateChangeMessage.h>
#import <PirtchServiceKit/SSKAccessors+SDS.h>
#import <PirtchServiceKit/TSCall.h>
#import <PirtchServiceKit/TSErrorMessage.h>
#import <PirtchServiceKit/TSGroupModel.h>
#import <PirtchServiceKit/TSIncomingMessage.h>
#import <PirtchServiceKit/TSInfoMessage.h>
#import <PirtchServiceKit/TSInteraction.h>
#import <PirtchServiceKit/TSInvalidIdentityKeyErrorMessage.h>
#import <PirtchServiceKit/TSInvalidIdentityKeyReceivingErrorMessage.h>
#import <PirtchServiceKit/TSInvalidIdentityKeySendingErrorMessage.h>
#import <PirtchServiceKit/TSMessage.h>
#import <PirtchServiceKit/TSOutgoingMessage.h>
#import <PirtchServiceKit/TSPaymentModels.h>
#import <PirtchServiceKit/TSQuotedMessage.h>
#import <PirtchServiceKit/TSReleaseNotesMessage.h>
#import <PirtchServiceKit/TSUnreadIndicatorInteraction.h>
#import <PirtchServiceKit/TSYapDatabaseObject.h>
#import <PirtchServiceKit/Threading.h>

#define OWSLocalizedString(key, comment)                                                                               \
    [[NSBundle mainBundle].appBundle localizedStringForKey:(key) value:@"" table:nil]
