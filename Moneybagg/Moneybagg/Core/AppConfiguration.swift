import Foundation

/// Central configuration for backend and deep-link behavior. Replace placeholders with environment-specific values.
enum AppConfiguration {
    static let apiBaseURL: URL = {
        guard let url = URL(string: ProcessInfo.processInfo.environment["MONEYBAGG_API_BASE"] ?? "https://api.moneyba.gg") else {
            fatalError("Invalid API base URL")
        }
        return url
    }()

    static let wsBaseURL: URL = {
        guard let url = URL(string: ProcessInfo.processInfo.environment["MONEYBAGG_WS_BASE"] ?? "wss://api.moneyba.gg/ws") else {
            fatalError("Invalid WebSocket base URL")
        }
        return url
    }()

    static let federationDomain = "moneyba.gg"
    static let payURLScheme = "moneyba.gg"
    static let universalLinkHost = "moneyba.gg"
}
