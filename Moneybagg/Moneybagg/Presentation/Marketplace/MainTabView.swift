import SwiftUI

struct MainTabView: View {
    @Bindable var container: ServiceContainer
    @State private var selected: MarketplaceVertical = .adultContent

    var body: some View {
        VStack(spacing: 0) {
            if let handle = container.pendingPayHandle {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text(String(localized: "Pay link"))
                            .font(.caption)
                            .foregroundStyle(.secondary)
                        Text(handle)
                            .font(.subheadline.bold())
                            .lineLimit(1)
                    }
                    Spacer()
                    Button(String(localized: "Dismiss")) {
                        container.pendingPayHandle = nil
                    }
                    .buttonStyle(.bordered)
                }
                .padding()
                .background(Color.orange.opacity(0.15))
            }
            TabView(selection: $selected) {
                AdultMarketplaceView(container: container)
                    .tabItem {
                        Label(String(localized: "Adult"), systemImage: "sparkles")
                    }
                    .tag(MarketplaceVertical.adultContent)

                JunkyardMarketplaceView(container: container)
                    .tabItem {
                        Label(String(localized: "Junkyard"), systemImage: "shippingbox")
                    }
                    .tag(MarketplaceVertical.junkyardSalvage)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
        }
        .tint(.orange)
    }
}
