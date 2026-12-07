// SPDX-License-Identifier: MIT
// Copyright © 2018-2023 WireGuard LLC. All Rights Reserved.

import XCTest

/* The test target compiles TunnelActivationAuthentication.swift itself, so the
 * type under test is part of this module and needs no import.
 */
final class TunnelActivationAuthenticationTests: XCTestCase {

    private var key: String {
        return TunnelActivationAuthentication.providerConfigurationKey
    }

    /* The key is part of the on-disk format of the tunnel's provider configuration.
     * Renaming it would silently drop the setting of every existing tunnel, so it is
     * pinned here deliberately rather than tested through the accessors alone.
     */
    func testProviderConfigurationKeyIsStable() {
        XCTAssertEqual(TunnelActivationAuthentication.providerConfigurationKey, "RequiresAuthentication")
    }

    // MARK: - Reading

    func testMissingProviderConfigurationDoesNotRequireAuthentication() {
        XCTAssertFalse(TunnelActivationAuthentication.isRequired(in: nil))
    }

    func testEmptyProviderConfigurationDoesNotRequireAuthentication() {
        XCTAssertFalse(TunnelActivationAuthentication.isRequired(in: [:]))
    }

    func testUnrelatedProviderConfigurationDoesNotRequireAuthentication() {
        XCTAssertFalse(TunnelActivationAuthentication.isRequired(in: ["UID": 501]))
    }

    func testStoredTrueRequiresAuthentication() {
        XCTAssertTrue(TunnelActivationAuthentication.isRequired(in: [key: true]))
    }

    func testStoredFalseDoesNotRequireAuthentication() {
        XCTAssertFalse(TunnelActivationAuthentication.isRequired(in: [key: false]))
    }

    func testNonBooleanStoredValueDoesNotRequireAuthentication() {
        XCTAssertFalse(TunnelActivationAuthentication.isRequired(in: [key: "true"]))
        XCTAssertFalse(TunnelActivationAuthentication.isRequired(in: [key: ["nested": true]]))
    }

    // MARK: - Writing

    func testApplyingTrueSetsTheKey() {
        let providerConfiguration = TunnelActivationAuthentication.apply(isRequired: true, to: nil)
        XCTAssertEqual(providerConfiguration?.count, 1)
        XCTAssertEqual(providerConfiguration?[key] as? Bool, true)
    }

    func testApplyingFalseToAbsentConfigurationYieldsNoProviderConfiguration() {
        XCTAssertNil(TunnelActivationAuthentication.apply(isRequired: false, to: nil))
    }

    func testApplyingFalseRemovesTheKeyButKeepsUnrelatedEntries() {
        let providerConfiguration = TunnelActivationAuthentication.apply(isRequired: false, to: [key: true, "UID": 501])
        XCTAssertEqual(providerConfiguration?.count, 1)
        XCTAssertNil(providerConfiguration?[key])
        XCTAssertEqual(providerConfiguration?["UID"] as? Int, 501)
    }

    func testApplyingFalseWithoutOtherEntriesYieldsNoProviderConfiguration() {
        XCTAssertNil(TunnelActivationAuthentication.apply(isRequired: false, to: [key: true]))
    }

    func testApplyingTrueKeepsUnrelatedEntries() {
        let providerConfiguration = TunnelActivationAuthentication.apply(isRequired: true, to: ["UID": 501])
        XCTAssertEqual(providerConfiguration?.count, 2)
        XCTAssertEqual(providerConfiguration?[key] as? Bool, true)
        XCTAssertEqual(providerConfiguration?["UID"] as? Int, 501)
    }

    func testApplyingDoesNotModifyTheGivenProviderConfiguration() {
        let original: [String: Any] = ["UID": 501]
        _ = TunnelActivationAuthentication.apply(isRequired: true, to: original)
        XCTAssertEqual(original.count, 1)
        XCTAssertNil(original[key])
    }

    // MARK: - Round-tripping

    func testRequirednessSurvivesAWriteAndReadRoundTrip() {
        for isRequired in [true, false] {
            let providerConfiguration = TunnelActivationAuthentication.apply(isRequired: isRequired, to: ["UID": 501])
            XCTAssertEqual(TunnelActivationAuthentication.isRequired(in: providerConfiguration), isRequired)
        }
    }

    func testWritingTwiceIsIdempotent() {
        for isRequired in [true, false] {
            let once = TunnelActivationAuthentication.apply(isRequired: isRequired, to: ["UID": 501])
            let twice = TunnelActivationAuthentication.apply(isRequired: isRequired, to: once)
            XCTAssertEqual(twice?.count, once?.count)
            XCTAssertEqual(TunnelActivationAuthentication.isRequired(in: twice), isRequired)
        }
    }
}
