import Foundation

/// Box.com evidence bundle status for a transaction or inventory unit (legal record — external system of truth).
struct BoxEvidenceBundle: Identifiable, Codable, Hashable, Sendable {
    var id: String
    var unitId: String
    var boxFolderURL: URL?
    var status: EvidenceStatus
    var lastUpdated: Date
    var documentCount: Int
}

enum EvidenceStatus: String, Codable, Hashable, Sendable {
    case pendingUpload
    case processing
    case complete
    case failed
}
