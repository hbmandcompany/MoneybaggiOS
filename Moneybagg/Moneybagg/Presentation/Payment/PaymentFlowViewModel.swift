import Foundation
import Observation

@Observable
@MainActor
final class PaymentFlowViewModel {
    private let payments: PaymentRepositoryProtocol
    private let unitId: String
    private let amountSatoshis: Int64

    var invoice: Invoice?
    var status: InvoiceStatus?
    var errorMessage: String?
    var isCreating = false
    var isPolling = false

    init(payments: PaymentRepositoryProtocol, unitId: String, amountSatoshis: Int64) {
        self.payments = payments
        self.unitId = unitId
        self.amountSatoshis = amountSatoshis
    }

    func createInvoice() async {
        isCreating = true
        errorMessage = nil
        defer { isCreating = false }
        do {
            let req = BTCPayInvoiceRequest(
                unitId: unitId,
                amountSatoshis: amountSatoshis,
                preferLightning: true,
                buyerNote: nil
            )
            invoice = try await payments.createInvoice(request: req)
            if let invoice {
                await poll(for: invoice.id)
            }
        } catch {
            errorMessage = (error as? LocalizedError)?.errorDescription ?? error.localizedDescription
        }
    }

    func poll(for invoiceId: String) async {
        isPolling = true
        defer { isPolling = false }
        for await next in payments.streamInvoiceStatus(invoiceId: invoiceId) {
            status = next
            if next == .paid {
                break
            }
        }
    }
}
