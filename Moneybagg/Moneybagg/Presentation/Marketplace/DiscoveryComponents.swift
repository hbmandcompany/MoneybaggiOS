import SwiftUI

struct MarketplaceSearchBar: View {
    @Binding var text: String
    var placeholder: String = String(localized: "Search listings")

    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundStyle(.secondary)
            TextField(placeholder, text: $text)
                .textInputAutocapitalization(.never)
        }
        .padding(10)
        .background(Color.white.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: 10))
    }
}

struct UnitRow: View {
    let unit: MarketplaceUnit

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Text(unit.title)
                    .font(.headline)
                Spacer()
                if let sats = unit.priceHintSatoshis {
                    Text("\(sats) sats")
                        .font(.caption.monospacedDigit())
                        .foregroundStyle(.secondary)
                }
            }
            Text(unit.summary)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(2)
            Text(unit.sellerHandle)
                .font(.caption)
                .foregroundStyle(.orange)
        }
        .padding(.vertical, 6)
    }
}
