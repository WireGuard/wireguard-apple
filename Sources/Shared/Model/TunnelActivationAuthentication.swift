// SPDX-License-Identifier: MIT
// Copyright © 2018-2023 WireGuard LLC. All Rights Reserved.

/* Per-tunnel setting controlling whether the user has to authenticate -- with
 * biometrics, the device passcode, an Apple Watch, or any other method the
 * OS considers suitable -- before a tunnel may be activated from the app.
 *
 * The setting is app-side policy rather than part of the WireGuard configuration,
 * so it is not written into the wg-quick config and not shown to the user as
 * tunnel content. It travels with the tunnel instead, in the provider
 * configuration of the tunnel's protocol.
 */
enum TunnelActivationAuthentication {
    static let providerConfigurationKey = "RequiresAuthentication"

    static func isRequired(in providerConfiguration: [String: Any]?) -> Bool {
        return providerConfiguration?[providerConfigurationKey] as? Bool ?? false
    }

    static func apply(isRequired: Bool, to providerConfiguration: [String: Any]?) -> [String: Any]? {
        var updatedProviderConfiguration = providerConfiguration ?? [:]
        if isRequired {
            updatedProviderConfiguration[providerConfigurationKey] = true
        } else {
            updatedProviderConfiguration.removeValue(forKey: providerConfigurationKey)
        }
        return updatedProviderConfiguration.isEmpty ? nil : updatedProviderConfiguration
    }
}
