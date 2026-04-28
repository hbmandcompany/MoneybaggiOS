import Foundation

enum APIError: Error, LocalizedError {
    case invalidURL
    case unauthorized
    case server(Int, String?)
    case decoding(Error)
    case transport(Error)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return String(localized: "Invalid request URL.")
        case .unauthorized:
            return String(localized: "Session expired. Sign in again.")
        case .server(let code, let message):
            return message ?? String(localized: "Server error (\(code)).")
        case .decoding:
            return String(localized: "Could not read server response.")
        case .transport:
            return String(localized: "Network error. Check your connection.")
        }
    }
}

/// All BTCPay, Box, and federation calls go through authenticated backend routes — **never** embed store credentials in the client.
actor APIClient {
    private let baseURL: URL
    private let urlSession: URLSession
    private let tokenProvider: @Sendable () -> String?

    init(
        baseURL: URL = AppConfiguration.apiBaseURL,
        urlSession: URLSession = .shared,
        tokenProvider: @escaping @Sendable () -> String? = { nil }
    ) {
        self.baseURL = baseURL
        self.urlSession = urlSession
        self.tokenProvider = tokenProvider
    }

    func get<T: Decodable>(_ path: String, query: [String: String] = [:]) async throws -> T {
        try await request(path: path, method: "GET", query: query, body: nil)
    }

    func post<T: Decodable, B: Encodable>(_ path: String, body: B) async throws -> T {
        let encoder = JSONEncoder()
        encoder.dateEncodingStrategy = .iso8601
        let data = try encoder.encode(body)
        return try await request(path: path, method: "POST", query: [:], body: data)
    }

    private func request<T: Decodable>(
        path: String,
        method: String,
        query: [String: String],
        body: Data?
    ) async throws -> T {
        guard var components = URLComponents(url: baseURL.appendingPathComponent(path), resolvingAgainstBaseURL: false) else {
            throw APIError.invalidURL
        }
        if !query.isEmpty {
            components.queryItems = query.map { URLQueryItem(name: $0.key, value: $0.value) }
        }
        guard let url = components.url else { throw APIError.invalidURL }

        var request = URLRequest(url: url)
        request.httpMethod = method
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        if let body {
            request.httpBody = body
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }
        if let token = tokenProvider() {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await urlSession.data(for: request)
        } catch {
            throw APIError.transport(error)
        }

        guard let http = response as? HTTPURLResponse else {
            throw APIError.server(-1, nil)
        }

        switch http.statusCode {
        case 200 ..< 300:
            break
        case 401:
            throw APIError.unauthorized
        default:
            let message = String(data: data, encoding: .utf8)
            throw APIError.server(http.statusCode, message)
        }

        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .iso8601
        do {
            return try decoder.decode(T.self, from: data)
        } catch {
            throw APIError.decoding(error)
        }
    }
}
