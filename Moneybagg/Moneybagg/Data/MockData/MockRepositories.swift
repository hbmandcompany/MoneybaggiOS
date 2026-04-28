import Foundation

/// Deterministic mocks for Xcode previews and offline UI review without a backend.
enum MockData {
    static let sampleUser = User(
        id: "user-1",
        email: "buyer@example.com",
        displayName: "Preview Buyer",
        roles: [.consumer],
        complianceFlags: [],
        adultVerticalVerified: true
    )

    static let adultUnits: [MarketplaceUnit] = [
        MarketplaceUnit(
            id: "adult-1",
            vertical: .adultContent,
            title: "Creator drop — limited series",
            summary: "Gated digital content. Payment unlocks full access.",
            sellerHandle: "creator123@\(AppConfiguration.federationDomain)",
            priceHintSatoshis: 50_000,
            currencyDisplay: "BTC",
            previewAssetURL: nil,
            isGated: true,
            tags: ["digital", "exclusive"],
            createdAt: Date()
        )
    ]

    static let junkUnits: [MarketplaceUnit] = [
        MarketplaceUnit(
            id: "junk-1",
            vertical: .junkyardSalvage,
            title: "Aluminum engine block — yard A",
            summary: "As-is salvage. Advisory valuation available after photo submission.",
            sellerHandle: "scrapkings@\(AppConfiguration.federationDomain)",
            priceHintSatoshis: 2_000_000,
            currencyDisplay: "BTC",
            previewAssetURL: nil,
            isGated: false,
            tags: ["engine", "aluminum"],
            createdAt: Date()
        )
    ]

    static func sampleInvoice(for unitId: String) -> Invoice {
        Invoice(
            id: "inv-preview",
            unitId: unitId,
            amountSatoshis: 50_000,
            paymentMethodPreference: .lightningPreferred,
            lightningInvoice: "lnbc500u1p...preview",
            onchainAddress: "bc1qexample000000000000000000000000000000",
            checkoutLink: URL(string: "https://pay.moneyba.gg/i/inv-preview"),
            status: .pending,
            expiresAt: Date().addingTimeInterval(3600),
            sellerDestinationSummary: "Pays directly to seller wallet (non-custodial)."
        )
    }
}

struct MockMarketplaceRepository: MarketplaceRepositoryProtocol {
    func fetchUnits(filters: MarketplaceSearchFilters) async throws -> [MarketplaceUnit] {
        let all = MockData.adultUnits + MockData.junkUnits
        return all.filter { unit in
            if let v = filters.vertical, unit.vertical != v { return false }
            if !filters.query.isEmpty, !unit.title.localizedCaseInsensitiveContains(filters.query) { return false }
            return true
        }
    }

    func fetchUnit(id: String) async throws -> MarketplaceUnit {
        let all = MockData.adultUnits + MockData.junkUnits
        guard let u = all.first(where: { $0.id == id }) else {
            throw APIError.server(404, "Unit not found")
        }
        return u
    }
}

struct MockPaymentRepository: PaymentRepositoryProtocol {
    func createInvoice(request: BTCPayInvoiceRequest) async throws -> Invoice {
        MockData.sampleInvoice(for: request.unitId)
    }

    func fetchInvoice(id: String) async throws -> Invoice {
        MockData.sampleInvoice(for: "mock")
    }

    func streamInvoiceStatus(invoiceId: String) -> AsyncStream<InvoiceStatus> {
        AsyncStream { continuation in
            continuation.yield(.pending)
            continuation.yield(.paid)
            continuation.finish()
        }
    }
}

struct MockAuthRepository: AuthRepositoryProtocol {
    func login(credentials: AuthCredentials) async throws -> LoginResponse {
        LoginResponse(user: MockData.sampleUser, accessToken: "mock-token", refreshToken: nil)
    }

    func register(credentials: AuthCredentials, displayName: String?) async throws -> LoginResponse {
        try await login(credentials: credentials)
    }
}

struct MockFederationRepository: FederationRepositoryProtocol {
    func lookup(handle: String) async throws -> FederationRecord {
        FederationRecord(stellarAddress: "GXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXXX", memo: nil, memoType: nil, moneybaHandle: handle)
    }

    func claimHandle(_ request: FederationClaimRequest) async throws -> FederationRecord {
        let h = request.requestedHandle.contains("@") ? request.requestedHandle : "\(request.requestedHandle)@\(AppConfiguration.federationDomain)"
        return FederationRecord(stellarAddress: request.stellarAccountId, memo: nil, memoType: nil, moneybaHandle: h)
    }
}

struct MockAppraisalRepository: AppraisalRepositoryProtocol {
    func submitAppraisal(_ submission: AppraisalSubmission) async throws -> Appraisal {
        Appraisal(
            id: "appr-mock",
            unitId: "junk-1",
            advisoryLowUSD: 120,
            advisoryHighUSD: 220,
            rationaleSummary: String(localized: "Advisory range from preview model — not an offer. Verify with your own judgment."),
            generatedAt: Date(),
            evidenceBundleId: "box-mock"
        )
    }

    func fetchAppraisal(id: String) async throws -> Appraisal {
        Appraisal(
            id: id,
            unitId: "junk-1",
            advisoryLowUSD: 120,
            advisoryHighUSD: 220,
            rationaleSummary: String(localized: "Advisory range from preview model — not an offer. Verify with your own judgment."),
            generatedAt: Date(),
            evidenceBundleId: "box-mock"
        )
    }
}

struct MockEvidenceRepository: EvidenceRepositoryProtocol {
    func fetchEvidenceBundle(unitId: String) async throws -> BoxEvidenceBundle {
        BoxEvidenceBundle(
            id: "box-mock",
            unitId: unitId,
            boxFolderURL: URL(string: "https://app.box.com/folder/00000000000"),
            status: .complete,
            lastUpdated: Date(),
            documentCount: 3
        )
    }
}

struct MockWalletLinkRepository: WalletLinkRepositoryProtocol {
    func saveWalletMetadata(lightningAddress: String?, xpubFingerprint: String?) async throws -> WalletLinkSummary {
        WalletLinkSummary(lightningAddress: lightningAddress, xpubFingerprint: xpubFingerprint, note: String(localized: "Saved metadata only — keys never touch moneyba.gg servers."))
    }
}
