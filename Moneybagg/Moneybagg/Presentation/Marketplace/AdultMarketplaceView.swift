import SwiftUI

struct AdultMarketplaceView: View {
    @Bindable var container: ServiceContainer
    @State private var query = ""
    @State private var units: [MarketplaceUnit] = []
    @State private var error: String?
    @State private var showAgeNotice = true

    var body: some View {
        NavigationStack {
            List {
                if let user = container.session.currentUser {
                    Section {
                        ComplianceBanner(user: user)
                    }
                    .listRowInsets(EdgeInsets())
                    .listRowBackground(Color.clear)
                }
                if showAgeNotice {
                    Section {
                        VStack(alignment: .leading, spacing: 8) {
                            Label(String(localized: "Adult content"), systemImage: "18.circle")
                                .font(.headline)
                            Text(String(localized: "This tab may include adult digital goods. Access requires verified age in production builds."))
                                .font(.footnote)
                                .foregroundStyle(.secondary)
                            if container.session.currentUser?.adultVerticalVerified != true {
                                Text(String(localized: "Demo mode: previews only until verification is wired."))
                                    .font(.caption)
                                    .foregroundStyle(.orange)
                            }
                            Button(String(localized: "Dismiss")) {
                                showAgeNotice = false
                            }
                            .font(.caption)
                        }
                        .padding(.vertical, 4)
                    }
                }
                Section {
                    MarketplaceSearchBar(text: $query)
                        .listRowInsets(EdgeInsets(top: 8, leading: 0, bottom: 8, trailing: 0))
                        .listRowBackground(Color.clear)
                }
                Section(String(localized: "Discover")) {
                    ForEach(units) { unit in
                        NavigationLink(value: unit) {
                            UnitRow(unit: unit)
                        }
                    }
                }
                if let error {
                    Text(error)
                        .foregroundStyle(.red)
                        .font(.footnote)
                }
            }
            .navigationTitle(String(localized: "Adult marketplace"))
            .navigationDestination(for: MarketplaceUnit.self) { unit in
                ListingDetailView(container: container, unit: unit)
            }
            .toolbar {
                ToolbarItem(placement: .topBarTrailing) {
                    NavigationLink {
                        CreatorDashboardPlaceholderView(container: container)
                    } label: {
                        Image(systemName: "person.crop.square.filled.and.at.rectangle")
                    }
                }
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
            filters.vertical = .adultContent
            units = try await container.marketplace.fetchUnits(filters: filters)
        } catch {
            self.error = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
        }
    }
}
