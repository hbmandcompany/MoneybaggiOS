import Foundation
import Observation

/// Holds authenticated session state. Tokens live in Keychain; this object is in-memory only.
@Observable
@MainActor
final class SessionStore {
    var currentUser: User?
    var federationHandle: String?
    /// Read-only wallet linkage metadata (e.g. Lightning address, xpub fingerprint) — never private keys.
    var linkedWalletSummary: WalletLinkSummary?
    var isUnlocked: Bool = false

    var isAuthenticated: Bool { currentUser != nil }

    func signOut() {
        currentUser = nil
        federationHandle = nil
        linkedWalletSummary = nil
        isUnlocked = false
        KeychainService.delete(for: .accessToken)
        KeychainService.delete(for: .refreshToken)
    }

    func applyLogin(user: User, accessToken: String, refreshToken: String?) throws {
        currentUser = user
        if let data = accessToken.data(using: .utf8) {
            try KeychainService.save(data, for: .accessToken)
        }
        if let refreshToken, let data = refreshToken.data(using: .utf8) {
            try KeychainService.save(data, for: .refreshToken)
        }
    }
}

struct WalletLinkSummary: Equatable, Codable {
    var lightningAddress: String?
    var xpubFingerprint: String?
    var note: String?
}
