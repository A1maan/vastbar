import Foundation
import Testing
@testable import VastBarKit

struct VastAPIClientTests {
    @Test
    func decodesUserPayload() async throws {
        let session = MockHTTPSession(routes: [
            MockHTTPSession.Route(
                path: "/api/v0/users/current/",
                query: [:],
                statusCode: 200,
                data: try fixture(named: "user.json")
            )
        ])

        let client = VastAPIClient(apiKey: "vast-key", session: session)
        let user = try await client.fetchUser()

        #expect(user.email == "user@example.com")
        #expect(user.credit == 120.45)
        #expect(user.displayBalance == 120.45)
    }

    @Test
    func aggregatesPaginatedInstances() async throws {
        let session = MockHTTPSession(routes: [
            MockHTTPSession.Route(
                path: "/api/v1/instances/",
                query: ["limit": "25"],
                statusCode: 200,
                data: try fixture(named: "instances-page-1.json")
            ),
            MockHTTPSession.Route(
                path: "/api/v1/instances/",
                query: ["limit": "25", "after_token": "page-2"],
                statusCode: 200,
                data: try fixture(named: "instances-page-2.json")
            )
        ])

        let client = VastAPIClient(apiKey: "vast-key", session: session)
        let instances = try await client.fetchAllInstances()

        #expect(instances.count == 3)
        #expect(instances.map(\.id) == [101, 102, 103])
        #expect(instances[0].sshCommand == "ssh -p 12001 root@ssh101.vast.ai")
    }

    @Test
    func mapsUnauthorizedResponses() async {
        let session = MockHTTPSession(routes: [
            MockHTTPSession.Route(
                path: "/api/v0/users/current/",
                query: [:],
                statusCode: 401,
                data: Data()
            )
        ])

        let client = VastAPIClient(apiKey: "bad-key", session: session)

        await #expect(throws: VastAPIError.unauthorized) {
            _ = try await client.fetchUser()
        }
    }

    @Test
    func mapsRateLimitedResponses() async {
        let session = MockHTTPSession(routes: [
            MockHTTPSession.Route(
                path: "/api/v0/users/current/",
                query: [:],
                statusCode: 429,
                headers: ["Retry-After": "55"],
                data: Data()
            )
        ])

        let client = VastAPIClient(apiKey: "vast-key", session: session)

        await #expect(throws: VastAPIError.rateLimited(retryAfter: 55)) {
            _ = try await client.fetchUser()
        }
    }

    @Test
    func mapsMalformedPayloads() async throws {
        let session = MockHTTPSession(routes: [
            MockHTTPSession.Route(
                path: "/api/v0/users/current/",
                query: [:],
                statusCode: 200,
                data: try fixture(named: "malformed-user.json")
            )
        ])

        let client = VastAPIClient(apiKey: "vast-key", session: session)

        await #expect(throws: VastAPIError.decodingFailure) {
            _ = try await client.fetchUser()
        }
    }

    @Test
    func mapsOfflineErrors() async {
        let session = MockHTTPSession(error: URLError(.notConnectedToInternet))
        let client = VastAPIClient(apiKey: "vast-key", session: session)

        await #expect(throws: VastAPIError.offline) {
            _ = try await client.fetchUser()
        }
    }
}

private func fixture(named name: String) throws -> Data {
    let url = try #require(Bundle.module.url(forResource: name, withExtension: nil))
    return try Data(contentsOf: url)
}

private final class MockHTTPSession: HTTPClient, @unchecked Sendable {
    struct Route {
        let path: String
        let query: [String: String]
        let statusCode: Int
        var headers: [String: String] = [:]
        let data: Data
    }

    let routes: [Route]
    let error: Error?

    init(routes: [Route] = [], error: Error? = nil) {
        self.routes = routes
        self.error = error
    }

    func data(for request: URLRequest) async throws -> (Data, HTTPURLResponse) {
        if let error {
            throw error
        }

        guard let url = request.url else {
            throw URLError(.badURL)
        }

        let components = URLComponents(url: url, resolvingAgainstBaseURL: false)
        let query = Dictionary(uniqueKeysWithValues: (components?.queryItems ?? []).map { ($0.name, $0.value ?? "") })

        let requestedPath = normalized(path: url.path)
        guard let route = routes.first(where: { normalized(path: $0.path) == requestedPath && $0.query == query }) else {
            throw URLError(.resourceUnavailable)
        }

        let response = HTTPURLResponse(
            url: url,
            statusCode: route.statusCode,
            httpVersion: nil,
            headerFields: route.headers
        )!
        return (route.data, response)
    }

    private func normalized(path: String) -> String {
        if path.count > 1 && path.hasSuffix("/") {
            return String(path.dropLast())
        }

        return path
    }
}
