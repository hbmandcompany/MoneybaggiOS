import SwiftUI

struct LoginFlowView: View {
    @Bindable var container: ServiceContainer
    @State private var email = ""
    @State private var password = ""
    @State private var displayName = ""
    @State private var isRegister = false
    @State private var isLoading = false
    @State private var errorMessage: String?

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 20) {
                Text("Hated By Many LLC")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                Text("moneyba.gg")
                    .font(.largeTitle.bold())
                Text(String(localized: "Non-custodial settlement. Bitcoin only. You keep your keys."))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                Toggle(String(localized: "Create account"), isOn: $isRegister)
                TextField(String(localized: "Email"), text: $email)
                    .textContentType(.username)
                    .keyboardType(.emailAddress)
                    .textInputAutocapitalization(.never)
                    .autocorrectionDisabled()
                SecureField(String(localized: "Password"), text: $password)
                    .textContentType(isRegister ? .newPassword : .password)
                if isRegister {
                    TextField(String(localized: "Display name (optional)"), text: $displayName)
                }
                if let errorMessage {
                    Text(errorMessage)
                        .font(.footnote)
                        .foregroundStyle(.red)
                }
                Button {
                    Task { await submit() }
                } label: {
                    if isLoading {
                        ProgressView()
                            .tint(.white)
                            .frame(maxWidth: .infinity)
                    } else {
                        Text(isRegister ? String(localized: "Register") : String(localized: "Sign in"))
                            .frame(maxWidth: .infinity)
                    }
                }
                .buttonStyle(.borderedProminent)
                .disabled(isLoading || email.isEmpty || password.isEmpty)

                NavigationLink(String(localized: "Connect wallet (read-only metadata)")) {
                    WalletConnectionView(container: container)
                }
                NavigationLink(String(localized: "Claim @moneyba.gg handle")) {
                    FederationClaimView(container: container)
                }
                NavigationLink(String(localized: "Adult vertical — age verification")) {
                    AgeVerificationPlaceholderView()
                }
                Spacer()
            }
            .padding()
        }
    }

    private func submit() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            let creds = AuthCredentials(email: email, password: password)
            let response: LoginResponse
            if isRegister {
                response = try await container.auth.register(credentials: creds, displayName: displayName.isEmpty ? nil : displayName)
            } else {
                response = try await container.auth.login(credentials: creds)
            }
            try container.session.applyLogin(user: response.user, accessToken: response.accessToken, refreshToken: response.refreshToken)
            container.session.isUnlocked = true
        } catch {
            errorMessage = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
        }
    }
}
