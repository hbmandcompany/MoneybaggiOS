import Foundation

struct AppraisalRepository: AppraisalRepositoryProtocol {
    private let client: APIClient

    init(client: APIClient) {
        self.client = client
    }

    func submitAppraisal(_ submission: AppraisalSubmission) async throws -> Appraisal {
        // Production: multipart `/v1/appraisal/submit`. Stub uses JSON metadata; photos uploaded via pre-signed URLs.
        struct Body: Encodable {
            var title: String
            var description: String
            var photoCount: Int
        }
        return try await client.post("/v1/appraisal/submit", body: Body(title: submission.title, description: submission.description, photoCount: submission.photoData.count))
    }

    func fetchAppraisal(id: String) async throws -> Appraisal {
        try await client.get("/v1/appraisal/\(id)", query: [:])
    }
}
