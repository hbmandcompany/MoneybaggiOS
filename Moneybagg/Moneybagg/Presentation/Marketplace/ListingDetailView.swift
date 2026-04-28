import SwiftUI

struct ListingDetailView: View {
    @Bindable var container: ServiceContainer
    let unit: MarketplaceUnit
    @State private var evidence: BoxEvidenceBundle?
    @State private var evidenceError: String?

    var body: some View {
        List {
            Section {
                VStack(alignment: .leading, spacing: 8) {
                    Text(unit.title)
                        .font(.title2.bold())
                    Text(unit.summary)
                        .foregroundStyle(.secondary)
                    Text(unit.sellerHandle)
                        .font(.subheadline)
                        .foregroundStyle(.orange)
                }
            }
            if unit.isGated {
                Section(String(localized: "Access")) {
                    Text(String(localized: "Full content unlocks after on-chain or Lightning payment confirms to the seller. moneyba.gg does not custody funds."))
                        .font(.footnote)
                }
            }
            Section {
                NavigationLink(String(localized: "Pay with Bitcoin (BTCPay)")) {
                    PaymentFlowView(container: container, unit: unit)
                }
                NavigationLink(String(localized: "Evidence bundle (Box.com)")) {
                    EvidenceStatusView(bundle: evidence, error: evidenceError, unitId: unit.id)
                }
            }
        }
        .navigationTitle(String(localized: "Listing"))
        .task {
            await loadEvidence()
        }
    }

    private func loadEvidence() async {
        do {
            evidence = try await container.evidence.fetchEvidenceBundle(unitId: unit.id)
        } catch {
            evidenceError = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
        }
    }
}
