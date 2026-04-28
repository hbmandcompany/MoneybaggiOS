import Foundation

struct User: Identifiable, Codable, Hashable, Sendable {
    var id: String
    var email: String
    var displayName: String?
    var roles: Set<UserRole>
    var complianceFlags: Set<ComplianceFlag>
    var adultVerticalVerified: Bool
}

enum UserRole: String, Codable, Hashable, Sendable {
    case consumer
    case creator
    case junkyardVendor
    case admin
}

enum ComplianceFlag: String, Codable, Hashable, Sendable {
    case sanctionsReviewRequired
    case regionBlocked
}

struct AuthCredentials: Sendable {
    var email: String
    var password: String
}

struct LoginResponse: Codable, Sendable {
    var user: User
    var accessToken: String
    var refreshToken: String?
}
