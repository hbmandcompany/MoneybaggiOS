import Foundation

/// Stellar Federation lookup result for human-readable routing (e.g. creator@moneyba.gg).
struct FederationRecord: Codable, Hashable, Sendable {
    var stellarAddress: String
    var memo: String?
    var memoType: String?
    var moneybaHandle: String
}

struct FederationClaimRequest: Codable, Sendable {
    var requestedHandle: String
    var stellarAccountId: String
}
