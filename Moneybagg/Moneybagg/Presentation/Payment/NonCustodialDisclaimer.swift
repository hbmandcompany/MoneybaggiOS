import SwiftUI

struct NonCustodialDisclaimer: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(String(localized: "Non-custodial payment"), systemImage: "bitcoinsign.circle.fill")
                .font(.headline)
            Text(String(localized: "You pay directly to the seller’s wallet. moneyba.gg never holds your Bitcoin, never has your private keys, and never takes custody of funds for this settlement."))
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color.orange.opacity(0.12))
        .clipShape(RoundedRectangle(cornerRadius: 12))
        .accessibilityElement(children: .combine)
    }
}
