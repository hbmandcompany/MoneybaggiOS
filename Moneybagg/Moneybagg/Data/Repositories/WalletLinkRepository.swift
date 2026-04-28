import Foundation

struct WalletLinkRepository: WalletLinkRepositoryProtocol {
    private let client: APIClient

    init(client: APIClient) {
        self.client = client
    }

    func saveWalletMetadata(lightningAddress: String?, xpubFingerprint: String?) async throws -> WalletLinkSummary {
        struct Body: Encodable {
            var lightningAddress: String?
            var xpubFingerprint: String?
        }
        return try await client.post("/v1/users/me/wallet-metadata", body: Body(lightningAddress: lightningAddress, xpubFingerprint: xpubFingerprint))
    }
}
