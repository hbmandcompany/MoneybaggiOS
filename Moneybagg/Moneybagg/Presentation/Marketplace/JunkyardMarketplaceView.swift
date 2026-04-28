import SwiftUI

struct JunkyardMarketplaceView: View {
    @Bindable var container: ServiceContainer
    @State private var query = ""
    @State private var units: [MarketplaceUnit] = []
    @State private var error: String?

    var body: some View {
        NavigationStack {
            List {
                Section {
                    MarketplaceSearchBar(text: $query, placeholder: String(localized: "Search salvage, parts, yards"))
                        .listRowInsets(EdgeInsets(top: 8, leading: 0, bottom: 8, trailing: 0))
                        .listRowBackground(Color.clear)
                }
                Section(String(localized: "Inventory")) {
                    ForEach(units) { unit in
                        NavigationLink(value: unit) {
                            UnitRow(unit: unit)
                        }
                    }
                }
                Section {
                    NavigationLink(String(localized: "Submit item for advisory appraisal")) {
                        JunkyardSubmissionView(container: container)
                    }
                }
                if let error {
                    Text(error)
                        .foregroundStyle(.red)
                        .font(.footnote)
                }
            }
            .navigationTitle(String(localized: "Junkyard / salvage"))
            .navigationDestination(for: MarketplaceUnit.self) { unit in
                ListingDetailView(container: container, unit: unit)
            }
            .task(id: query) {
                await load()
            }
            .refreshable {
                await load()
            }
        }
    }

    private func load() async {
        error = nil
        do {
            var filters = MarketplaceSearchFilters()
            filters.query = query
            filters.vertical = .junkyardSalvage
            units = try await container.marketplace.fetchUnits(filters: filters)
        } catch {
            self.error = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
        }
    }
}
