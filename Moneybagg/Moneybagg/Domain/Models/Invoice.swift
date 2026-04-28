import Foundation

/// Server-generated BTCPay-backed invoice metadata. Payment is always user → seller; platform is non-custodial.
struct Invoice: Identifiable, Codable, Hashable, Sendable {
    var id: String
    var unitId: String
    var amountSatoshis: Int64
    var paymentMethodPreference: PaymentMethodPreference
    var lightningInvoice: String?
    var onchainAddress: String?
    var checkoutLink: URL?
    var status: InvoiceStatus
    var expiresAt: Date?
    var sellerDestinationSummary: String
}

enum PaymentMethodPreference: String, Codable, Hashable, Sendable {
    case lightningPreferred
    case onChainFallback
}

enum InvoiceStatus: String, Codable, Hashable, Sendable {
    case new
    case pending
    case paid
    case expired
    case invalid
}
