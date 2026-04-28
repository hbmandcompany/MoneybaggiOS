import Foundation

struct AuthRepository: AuthRepositoryProtocol {
    private let client: APIClient

    init(client: APIClient) {
        self.client = client
    }

    func login(credentials: AuthCredentials) async throws -> LoginResponse {
        struct Body: Encodable {
            var email: String
            var password: String
        }
        return try await client.post("/v1/auth/login", body: Body(email: credentials.email, password: credentials.password))
    }

    func register(credentials: AuthCredentials, displayName: String?) async throws -> LoginResponse {
        struct Body: Encodable {
            var email: String
            var password: String
            var displayName: String?
        }
        return try await client.post("/v1/auth/register", body: Body(email: credentials.email, password: credentials.password, displayName: displayName))
    }
}
