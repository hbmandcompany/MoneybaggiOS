import Foundation

/// Advisory valuation from the LLaMA pipeline — informational only; not a bid or offer from moneyba.gg.
struct Appraisal: Identifiable, Codable, Hashable, Sendable {
    var id: String
    var unitId: String
    var advisoryLowUSD: Decimal?
    var advisoryHighUSD: Decimal?
    var rationaleSummary: String
    var generatedAt: Date
    var evidenceBundleId: String?
}

struct AppraisalSubmission: Sendable {
    var title: String
    var description: String
    var photoData: [Data]
}
