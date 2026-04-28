import Foundation

struct FederationRepository: FederationRepositoryProtocol {
    private let client: APIClient

    init(client: APIClient) {
        self.client = client
    }

    func lookup(handle: String) async throws -> FederationRecord {
        try await client.get("/v1/federation/lookup", query: ["handle": handle])
    }

    func claimHandle(_ request: FederationClaimRequest) async throws -> FederationRecord {
        try await client.post("/v1/federation/claim", body: request)
    }
}
