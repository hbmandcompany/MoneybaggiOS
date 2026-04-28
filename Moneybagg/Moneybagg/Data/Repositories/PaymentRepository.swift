import Foundation

struct PaymentRepository: PaymentRepositoryProtocol {
    private let client: APIClient

    init(client: APIClient) {
        self.client = client
    }

    func createInvoice(request: BTCPayInvoiceRequest) async throws -> Invoice {
        try await client.post("/v1/btcpay/invoice", body: request)
    }

    func fetchInvoice(id: String) async throws -> Invoice {
        try await client.get("/v1/invoices/\(id)", query: [:])
    }

    /// Polls invoice status until terminal state. Replace with WebSocket when backend exposes `/payments/stream`.
    func streamInvoiceStatus(invoiceId: String) -> AsyncStream<InvoiceStatus> {
        AsyncStream { continuation in
            let task = Task {
                var last: InvoiceStatus?
                while !Task.isCancelled {
                    do {
                        let invoice = try await fetchInvoice(id: invoiceId)
                        if invoice.status != last {
                            last = invoice.status
                            continuation.yield(invoice.status)
                        }
                        if invoice.status == .paid || invoice.status == .expired || invoice.status == .invalid {
                            continuation.finish()
                            return
                        }
                    } catch {
                        continuation.finish()
                        return
                    }
                    try? await Task.sleep(nanoseconds: 2_000_000_000)
                }
                continuation.finish()
            }
            continuation.onTermination = { _ in task.cancel() }
        }
    }
}
