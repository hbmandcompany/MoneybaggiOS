import Foundation

/// A listing in either vertical: adult digital goods or junkyard / salvage physical goods.
struct MarketplaceUnit: Identifiable, Codable, Hashable, Sendable {
    var id: String
    var vertical: MarketplaceVertical
    var title: String
    var summary: String
    var sellerHandle: String
    var priceHintSatoshis: Int64?
    var currencyDisplay: String
    var previewAssetURL: URL?
    var isGated: Bool
    var tags: [String]
    var createdAt: Date
}

enum MarketplaceVertical: String, Codable, Hashable, Sendable {
    case adultContent
    case junkyardSalvage
}

struct MarketplaceSearchFilters: Sendable {
    var query: String = ""
    var vertical: MarketplaceVertical?
    var tags: [String] = []
}
