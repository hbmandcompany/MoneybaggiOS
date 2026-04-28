import SwiftUI

/// Guides users to link **read-only** routing metadata (Lightning address, xpub fingerprint). No private keys.
struct WalletConnectionView: View {
    @Bindable var container: ServiceContainer
    @State private var lightning = ""
    @State private var xpubFingerprint = ""
    @State private var message: String?
    @State private var isSaving = false

    var body: some View {
        Form {
            Section {
                Text(String(localized: "You pay sellers directly. This app does not create or hold a custodial wallet. Link optional metadata so invoices route correctly."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
            Section(String(localized: "Lightning (optional)")) {
                TextField("you@wallet.com", text: $lightning)
                    .textInputAutocapitalization(.never)
                    .keyboardType(.emailAddress)
            }
            Section(String(localized: "On-chain xpub fingerprint (optional)")) {
                TextField(String(localized: "Fingerprint only, not full xpub"), text: $xpubFingerprint)
                    .textInputAutocapitalization(.never)
            }
            Section(String(localized: "BTCPay / external wallet")) {
                Text(String(localized: "Complete BTCPay pairing in your external wallet app or dashboard. Paste Lightning Address or node details there — never your seed phrase here."))
                    .font(.footnote)
            }
            if let message {
                Section {
                    Text(message)
                        .font(.footnote)
                }
            }
            Section {
                Button(String(localized: "Save metadata to profile")) {
                    Task { await save() }
                }
                .disabled(isSaving)
            }
        }
        .navigationTitle(String(localized: "Wallet link"))
    }

    private func save() async {
        isSaving = true
        message = nil
        defer { isSaving = false }
        do {
            let summary = try await container.walletLink.saveWalletMetadata(
                lightningAddress: lightning.isEmpty ? nil : lightning,
                xpubFingerprint: xpubFingerprint.isEmpty ? nil : xpubFingerprint
            )
            container.session.linkedWalletSummary = summary
            message = summary.note ?? String(localized: "Saved. Keys were never transmitted.")
        } catch {
            message = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
        }
    }
}
