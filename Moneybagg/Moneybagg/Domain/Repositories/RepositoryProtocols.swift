import Foundation

protocol AuthRepositoryProtocol: Sendable {
    func login(credentials: AuthCredentials) async throws -> LoginResponse
    func register(credentials: AuthCredentials, displayName: String?) async throws -> LoginResponse
}

protocol FederationRepositoryProtocol: Sendable {
    func lookup(handle: String) async throws -> FederationRecord
    func claimHandle(_ request: FederationClaimRequest) async throws -> FederationRecord
}

protocol MarketplaceRepositoryProtocol: Sendable {
    func fetchUnits(filters: MarketplaceSearchFilters) async throws -> [MarketplaceUnit]
    func fetchUnit(id: String) async throws -> MarketplaceUnit
}

protocol PaymentRepositoryProtocol: Sendable {
    func createInvoice(request: BTCPayInvoiceRequest) async throws -> Invoice
    func fetchInvoice(id: String) async throws -> Invoice
    func streamInvoiceStatus(invoiceId: String) -> AsyncStream<InvoiceStatus>
}

protocol AppraisalRepositoryProtocol: Sendable {
    func submitAppraisal(_ submission: AppraisalSubmission) async throws -> Appraisal
    func fetchAppraisal(id: String) async throws -> Appraisal
}

protocol EvidenceRepositoryProtocol: Sendable {
    func fetchEvidenceBundle(unitId: String) async throws -> BoxEvidenceBundle
}

protocol WalletLinkRepositoryProtocol: Sendable {
    /// Persists **metadata only** (Lightning address, xpub fingerprint). Never sends or stores private keys.
    func saveWalletMetadata(lightningAddress: String?, xpubFingerprint: String?) async throws -> WalletLinkSummary
}
