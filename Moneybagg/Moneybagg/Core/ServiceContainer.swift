import Foundation
import SwiftUI

/// Composition root for repositories. Toggle `useMockNetworking` for UI development without backend.
@Observable
@MainActor
final class ServiceContainer {
    var useMockNetworking: Bool
    var session: SessionStore
    var pendingPayHandle: String?

    init(useMockNetworking: Bool = true, session: SessionStore = SessionStore()) {
        self.useMockNetworking = useMockNetworking
        self.session = session
    }

    private func makeClient() -> APIClient {
        APIClient(tokenProvider: {
            (try? KeychainService.load(for: .accessToken)).flatMap { String(data: $0, encoding: .utf8) }
        })
    }

    var auth: AuthRepositoryProtocol {
        useMockNetworking ? MockAuthRepository() : AuthRepository(client: makeClient())
    }

    var federation: FederationRepositoryProtocol {
        useMockNetworking ? MockFederationRepository() : FederationRepository(client: makeClient())
    }

    var marketplace: MarketplaceRepositoryProtocol {
        useMockNetworking ? MockMarketplaceRepository() : MarketplaceRepository(client: makeClient())
    }

    var payments: PaymentRepositoryProtocol {
        useMockNetworking ? MockPaymentRepository() : PaymentRepository(client: makeClient())
    }

    var appraisal: AppraisalRepositoryProtocol {
        useMockNetworking ? MockAppraisalRepository() : AppraisalRepository(client: makeClient())
    }

    var evidence: EvidenceRepositoryProtocol {
        useMockNetworking ? MockEvidenceRepository() : EvidenceRepository(client: makeClient())
    }

    var walletLink: WalletLinkRepositoryProtocol {
        useMockNetworking ? MockWalletLinkRepository() : WalletLinkRepository(client: makeClient())
    }

    func handleOpenURL(_ url: URL) {
        guard url.scheme == AppConfiguration.payURLScheme else { return }
        if url.host == "pay" {
            let path = url.path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
            if !path.isEmpty {
                pendingPayHandle = path
            }
            return
        }
        let parts = url.pathComponents.filter { $0 != "/" }
        if parts.first == "pay", let handle = parts.dropFirst().first {
            pendingPayHandle = handle
        }
    }
}
