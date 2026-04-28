import SwiftUI

struct PaymentFlowView: View {
    let container: ServiceContainer
    let unit: MarketplaceUnit
    @State private var model: PaymentFlowViewModel

    init(container: ServiceContainer, unit: MarketplaceUnit) {
        self.container = container
        self.unit = unit
        let amount = unit.priceHintSatoshis ?? 50_000
        _model = State(wrappedValue: PaymentFlowViewModel(payments: container.payments, unitId: unit.id, amountSatoshis: amount))
    }

    private var amount: Int64 {
        unit.priceHintSatoshis ?? 50_000
    }

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 20) {
                NonCustodialDisclaimer()
                VStack(alignment: .leading, spacing: 8) {
                    Text(unit.title)
                        .font(.title3.bold())
                    Text(String(localized: "Seller: \(unit.sellerHandle)"))
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text(String(localized: "Amount (sats): \(amount)"))
                        .font(.headline)
                }
                if model.invoice == nil {
                    Button {
                        Task {
                            model = PaymentFlowViewModel(payments: container.payments, unitId: unit.id, amountSatoshis: amount)
                            await model.createInvoice()
                        }
                    } label: {
                        if model.isCreating {
                            ProgressView()
                        } else {
                            Text(String(localized: "Generate BTCPay invoice"))
                        }
                    }
                    .buttonStyle(.borderedProminent)
                }
                if let invoice = model.invoice {
                    invoiceSection(invoice)
                }
                if let status = model.status {
                    Text(String(localized: "Status: \(status.rawValue)"))
                        .font(.subheadline.bold())
                }
                if let error = model.errorMessage {
                    Text(error)
                        .foregroundStyle(.red)
                        .font(.footnote)
                }
            }
            .padding()
        }
        .navigationTitle(String(localized: "Pay"))
        .task(id: unit.id) {
            if model.invoice == nil, !model.isCreating {
                await model.createInvoice()
            }
        }
    }

    @ViewBuilder
    private func invoiceSection(_ invoice: Invoice) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            if let bolt11 = invoice.lightningInvoice {
                QRInvoiceView(payload: bolt11)
                Text(bolt11)
                    .font(.caption2.monospaced())
                    .textSelection(.enabled)
                    .lineLimit(5)
            }
            if let addr = invoice.onchainAddress {
                LabeledContent(String(localized: "On-chain fallback"), value: addr)
                    .font(.caption)
            }
            if let url = invoice.checkoutLink {
                Link(String(localized: "Open checkout in browser"), destination: url)
            }
            if model.isPolling {
                ProgressView(String(localized: "Waiting for payment confirmation…"))
            }
        }
    }
}
