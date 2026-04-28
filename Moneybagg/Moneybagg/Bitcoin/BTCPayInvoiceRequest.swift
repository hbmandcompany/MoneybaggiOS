import Foundation

/// Request body for `POST /btcpay/invoice` (proxied through your backend — never embed BTCPay admin keys in the app).
struct BTCPayInvoiceRequest: Codable, Sendable {
    var unitId: String
    var amountSatoshis: Int64
    var preferLightning: Bool
    var buyerNote: String?
}
