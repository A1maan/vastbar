import Foundation

public protocol HTTPClient: Sendable {
    func data(for request: URLRequest) async throws -> (Data, HTTPURLResponse)
}

extension URLSession: HTTPClient {
    public func data(for request: URLRequest) async throws -> (Data, HTTPURLResponse) {
        let (data, response) = try await data(for: request, delegate: nil)
        guard let httpResponse = response as? HTTPURLResponse else {
            throw VastAPIError.invalidResponse
        }

        return (data, httpResponse)
    }
}

public enum VastAPIError: Error, Equatable {
    case missingAPIKey
    case unauthorized
    case rateLimited(retryAfter: TimeInterval?)
    case offline
    case decodingFailure
    case invalidResponse
    case serverError(statusCode: Int)
    case networkFailure(description: String)
}

extension VastAPIError: LocalizedError {
    public var errorDescription: String? {
        switch self {
        case .missingAPIKey:
            return "The Vast.ai API key is missing."
        case .unauthorized:
            return "Vast.ai rejected the API key."
        case let .rateLimited(retryAfter):
            if let retryAfter {
                return "Vast.ai rate limited requests. Retry after \(Int(retryAfter)) seconds."
            }
            return "Vast.ai rate limited requests."
        case .offline:
            return "The Mac appears to be offline."
        case .decodingFailure:
            return "Vast.ai returned a payload that could not be decoded."
        case .invalidResponse:
            return "Vast.ai returned an invalid HTTP response."
        case let .serverError(statusCode):
            return "Vast.ai returned HTTP \(statusCode)."
        case let .networkFailure(description):
            return description
        }
    }
}

public struct VastAPIClient: Sendable {
    private let apiKey: String
    private let session: HTTPClient
    private let decoder: JSONDecoder
    private let baseURL = URL(string: "https://console.vast.ai")!

    public init(apiKey: String, session: HTTPClient = URLSession.shared) {
        self.apiKey = apiKey
        self.session = session
        self.decoder = JSONDecoder()
    }

    public func fetchUser() async throws -> VastUser {
        guard !apiKey.isEmpty else {
            throw VastAPIError.missingAPIKey
        }

        return try await execute(path: "/api/v0/users/current/", queryItems: [])
    }

    public func fetchAllInstances() async throws -> [VastInstance] {
        guard !apiKey.isEmpty else {
            throw VastAPIError.missingAPIKey
        }

        var allInstances: [VastInstance] = []
        var nextToken: String?

        repeat {
            var queryItems = [URLQueryItem(name: "limit", value: "25")]
            if let nextToken {
                queryItems.append(URLQueryItem(name: "after_token", value: nextToken))
            }

            let page: VastInstancesPage = try await execute(path: "/api/v1/instances/", queryItems: queryItems)
            allInstances.append(contentsOf: page.instances)
            nextToken = page.nextToken
        } while nextToken != nil

        return allInstances
    }

    private func execute<Response: Decodable>(path: String, queryItems: [URLQueryItem]) async throws -> Response {
        guard let endpointURL = URL(string: path, relativeTo: baseURL) else {
            throw VastAPIError.invalidResponse
        }

        var components = URLComponents(url: endpointURL, resolvingAgainstBaseURL: true)
        if !queryItems.isEmpty {
            components?.queryItems = queryItems
        }

        guard let url = components?.url else {
            throw VastAPIError.invalidResponse
        }

        var request = URLRequest(url: url)
        request.httpMethod = "GET"
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        request.timeoutInterval = 20

        do {
            let (data, response) = try await session.data(for: request)
            switch response.statusCode {
            case 200 ..< 300:
                do {
                    return try decoder.decode(Response.self, from: data)
                } catch {
                    throw VastAPIError.decodingFailure
                }
            case 401:
                throw VastAPIError.unauthorized
            case 429:
                let retryAfterHeader = response.value(forHTTPHeaderField: "Retry-After")
                throw VastAPIError.rateLimited(retryAfter: retryAfterHeader.flatMap(TimeInterval.init))
            default:
                throw VastAPIError.serverError(statusCode: response.statusCode)
            }
        } catch let error as VastAPIError {
            throw error
        } catch let error as URLError {
            if error.code == .notConnectedToInternet {
                throw VastAPIError.offline
            }

            throw VastAPIError.networkFailure(description: error.localizedDescription)
        } catch {
            throw VastAPIError.networkFailure(description: error.localizedDescription)
        }
    }
}
