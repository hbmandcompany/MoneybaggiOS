import SwiftUI

struct FederationClaimView: View {
    @Bindable var container: ServiceContainer
    @State private var handle = ""
    @State private var stellarAccount = ""
    @State private var lookupResult: FederationRecord?
    @State private var error: String?
    @State private var busy = false

    var body: some View {
        Form {
            Section(String(localized: "Your handle")) {
                TextField("creator123", text: $handle)
                    .textInputAutocapitalization(.never)
                Text("@\(AppConfiguration.federationDomain)")
                    .foregroundStyle(.secondary)
            }
            Section(String(localized: "Stellar account")) {
                TextField(String(localized: "Public account ID (G...)"), text: $stellarAccount)
                    .textInputAutocapitalization(.never)
            }
            Section {
                Button(String(localized: "Lookup federation")) {
                    Task { await runLookup() }
                }
                .disabled(busy || handle.isEmpty)
                Button(String(localized: "Claim / register handle")) {
                    Task { await runClaim() }
                }
                .disabled(busy || handle.isEmpty || stellarAccount.isEmpty)
            }
            if let lookupResult {
                Section(String(localized: "Result")) {
                    LabeledContent(String(localized: "Handle"), value: lookupResult.moneybaHandle)
                    LabeledContent(String(localized: "Stellar"), value: String(lookupResult.stellarAddress.prefix(12)) + "…")
                }
            }
            if let error {
                Text(error)
                    .foregroundStyle(.red)
                    .font(.footnote)
            }
        }
        .navigationTitle(String(localized: "Federation"))
    }

    private func fullHandle() -> String {
        handle.contains("@") ? handle : "\(handle)@\(AppConfiguration.federationDomain)"
    }

    private func runLookup() async {
        busy = true
        error = nil
        defer { busy = false }
        do {
            lookupResult = try await container.federation.lookup(handle: fullHandle())
            container.session.federationHandle = lookupResult?.moneybaHandle
        } catch {
            self.error = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
        }
    }

    private func runClaim() async {
        busy = true
        error = nil
        defer { busy = false }
        do {
            let req = FederationClaimRequest(requestedHandle: fullHandle(), stellarAccountId: stellarAccount)
            lookupResult = try await container.federation.claimHandle(req)
            container.session.federationHandle = lookupResult?.moneybaHandle
        } catch {
            self.error = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
        }
    }
}
