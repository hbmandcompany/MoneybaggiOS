import Foundation
import LocalAuthentication

/// Wraps LocalAuthentication for app unlock and sensitive-action gating. Does not store credentials.
@MainActor
final class BiometricAuthService: ObservableObject {
    @Published private(set) var biometryType: LABiometryType = .none

    init() {
        refreshBiometryType()
    }

    func refreshBiometryType() {
        let context = LAContext()
        _ = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: nil)
        biometryType = context.biometryType
    }

    /// Prompts for Face ID / Touch ID / device passcode as fallback when biometrics fail.
    func authenticate(reason: String) async throws {
        let context = LAContext()
        context.localizedCancelTitle = String(localized: "Cancel")
        var error: NSError?
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            if context.canEvaluatePolicy(.deviceOwnerAuthentication, error: &error) {
                try await evaluateDeviceOwner(context: context, reason: reason)
                return
            }
            throw error ?? BiometricError.notAvailable
        }
        try await evaluateBiometrics(context: context, reason: reason)
    }

    private func evaluateBiometrics(context: LAContext, reason: String) async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason) { success, error in
                if success {
                    continuation.resume()
                } else {
                    continuation.resume(throwing: error ?? BiometricError.failed)
                }
            }
        }
    }

    private func evaluateDeviceOwner(context: LAContext, reason: String) async throws {
        try await withCheckedThrowingContinuation { (continuation: CheckedContinuation<Void, Error>) in
            context.evaluatePolicy(.deviceOwnerAuthentication, localizedReason: reason) { success, error in
                if success {
                    continuation.resume()
                } else {
                    continuation.resume(throwing: error ?? BiometricError.failed)
                }
            }
        }
    }

    enum BiometricError: Error {
        case notAvailable
        case failed
    }
}
