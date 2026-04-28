import SwiftUI

/// Vendor / creator surface: invoices, payouts, uploads — expand per product roadmap.
struct CreatorDashboardPlaceholderView: View {
    @Bindable var container: ServiceContainer

    var body: some View {
        List {
            Section(String(localized: "Payout destination")) {
                Text(String(localized: "Configure xpub fingerprint or Lightning connection metadata only. Never paste seed phrases. Funds settle non-custodially to addresses you control."))
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                NavigationLink(String(localized: "Open wallet metadata")) {
                    WalletConnectionView(container: container)
                }
            }
            Section(String(localized: "Operations")) {
                Label(String(localized: "Invoice history (backend)"), systemImage: "doc.text")
                Label(String(localized: "Content uploads (adult vertical)"), systemImage: "square.and.arrow.up")
                Label(String(localized: "Disputes & evidence"), systemImage: "folder")
            }
        }
        .navigationTitle(String(localized: "Creator / vendor"))
    }
}
