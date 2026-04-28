import SwiftUI
import UIKit

struct RootView: View {
    @Bindable var container: ServiceContainer
    @Environment(\.scenePhase) private var scenePhase
    @StateObject private var biometrics = BiometricAuthService()

    var body: some View {
        Group {
            if !container.session.isAuthenticated {
                LoginFlowView(container: container)
            } else if !container.session.isUnlocked {
                AppLockView(container: container, biometrics: biometrics)
            } else {
                MainTabView(container: container)
            }
        }
        .preferredColorScheme(.dark)
        .onChange(of: scenePhase) { _, phase in
            if phase == .background, container.session.isAuthenticated {
                container.session.isUnlocked = false
            }
        }
    }
}

struct AppLockView: View {
    @Bindable var container: ServiceContainer
    @ObservedObject var biometrics: BiometricAuthService
    @State private var errorMessage: String?

    var body: some View {
        VStack(spacing: 24) {
            Image(systemName: "lock.shield.fill")
                .font(.system(size: 48))
                .symbolRenderingMode(.hierarchical)
            Text("moneyba.gg")
                .font(.title.bold())
            Text(String(localized: "Unlock to continue. Your keys and Bitcoin are never stored in this app."))
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .multilineTextAlignment(.center)
                .padding(.horizontal)
            if let errorMessage {
                Text(errorMessage)
                    .font(.footnote)
                    .foregroundStyle(.red)
            }
            Button {
                Task { await unlock() }
            } label: {
                Label(String(localized: "Unlock with Face ID / Touch ID"), systemImage: "faceid")
                    .frame(maxWidth: .infinity)
            }
            .buttonStyle(.borderedProminent)
            .padding(.horizontal, 32)
            Button(String(localized: "Sign out"), role: .destructive) {
                container.session.signOut()
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(uiColor: UIColor.systemBackground))
        .task {
            await unlock()
        }
    }

    private func unlock() async {
        errorMessage = nil
        do {
            try await biometrics.authenticate(reason: String(localized: "Authenticate to access your moneyba.gg session."))
            container.session.isUnlocked = true
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
