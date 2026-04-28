import Foundation

struct EvidenceRepository: EvidenceRepositoryProtocol {
    private let client: APIClient

    init(client: APIClient) {
        self.client = client
    }

    func fetchEvidenceBundle(unitId: String) async throws -> BoxEvidenceBundle {
        try await client.get("/v1/box/evidence/\(unitId)", query: [:])
    }
}
