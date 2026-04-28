import Foundation

struct MarketplaceRepository: MarketplaceRepositoryProtocol {
    private let client: APIClient

    init(client: APIClient) {
        self.client = client
    }

    func fetchUnits(filters: MarketplaceSearchFilters) async throws -> [MarketplaceUnit] {
        var query: [String: String] = [:]
        if !filters.query.isEmpty { query["q"] = filters.query }
        if let vertical = filters.vertical { query["vertical"] = vertical.rawValue }
        if !filters.tags.isEmpty { query["tags"] = filters.tags.joined(separator: ",") }
        return try await client.get("/v1/marketplace/units", query: query)
    }

    func fetchUnit(id: String) async throws -> MarketplaceUnit {
        try await client.get("/v1/marketplace/units/\(id)", query: [:])
    }
}
