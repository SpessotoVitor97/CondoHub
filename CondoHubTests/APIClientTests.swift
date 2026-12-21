//
//  APIClientTests.swift
//  CondoHubTests
//

import Foundation
import Testing
@testable import CondoHub

final class MockURLProtocol: URLProtocol {
    typealias Handler = @Sendable (URLRequest) throws -> (HTTPURLResponse, Data)

    private static let lock = NSLock()
    private static var handlers: [String: Handler] = [:]

    static func register(id: String, handler: @escaping Handler) {
        lock.lock()
        handlers[id] = handler
        lock.unlock()
    }

    static func unregister(id: String) {
        lock.lock()
        handlers.removeValue(forKey: id)
        lock.unlock()
    }

    static func makeSession(id: String, handler: @escaping Handler) -> URLSession {
        register(id: id, handler: handler)
        let config = URLSessionConfiguration.ephemeral
        config.protocolClasses = [MockURLProtocol.self]
        config.httpAdditionalHeaders = ["X-Mock-Session-ID": id]
        return URLSession(configuration: config)
    }

    override class func canInit(with request: URLRequest) -> Bool {
        true
    }

    override class func canonicalRequest(for request: URLRequest) -> URLRequest {
        request
    }

    override func startLoading() {
        let sessionID = request.value(forHTTPHeaderField: "X-Mock-Session-ID") ?? ""
        Self.lock.lock()
        let handler = Self.handlers[sessionID]
        Self.lock.unlock()

        guard let handler else {
            client?.urlProtocol(self, didFailWithError: URLError(.badURL))
            return
        }

        do {
            let (response, data) = try handler(request)
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }

    override func stopLoading() {}

    static func bodyData(from request: URLRequest) -> Data? {
        if let body = request.httpBody {
            return body
        }
        guard let stream = request.httpBodyStream else { return nil }
        stream.open()
        defer { stream.close() }
        var data = Data()
        let bufferSize = 4096
        let buffer = UnsafeMutablePointer<UInt8>.allocate(capacity: bufferSize)
        defer { buffer.deallocate() }
        while stream.hasBytesAvailable {
            let read = stream.read(buffer, maxLength: bufferSize)
            if read > 0 {
                data.append(buffer, count: read)
            } else {
                break
            }
        }
        return data
    }
}

struct APIClientTests {
    @Test func configurationResolvesEnvironmentAndMockFlags() {
        let defaultConfig = APIConfiguration.resolve(environment: [:], arguments: [])
        #expect(defaultConfig.baseURL.absoluteString == "http://localhost:8080")
        #expect(defaultConfig.apiV1BaseURL.absoluteString == "http://localhost:8080/api/v1")
        #expect(defaultConfig.useMockData == false)

        let envConfig = APIConfiguration.resolve(
            environment: [
                "CONDOHUB_API_BASE_URL": "http://127.0.0.1:9090/",
                "CONDOHUB_USE_MOCK_API": "1"
            ],
            arguments: []
        )
        #expect(envConfig.apiV1BaseURL.absoluteString == "http://127.0.0.1:9090/api/v1")
        #expect(envConfig.useMockData == true)

        let argConfig = APIConfiguration.resolve(environment: [:], arguments: ["--mock-api"])
        #expect(argConfig.useMockData == true)
    }

    @Test func attachesBearerTokenOnlyWhenAuthIsRequired() async throws {
        let id = UUID().uuidString
        defer { MockURLProtocol.unregister(id: id) }

        let session = MockURLProtocol.makeSession(id: id) { request in
            let response = HTTPURLResponse(
                url: request.url!,
                statusCode: 200,
                httpVersion: nil,
                headerFields: ["Content-Type": "application/json"]
            )!
            let auth = request.value(forHTTPHeaderField: "Authorization") ?? "none"
            let payload = try JSONSerialization.data(withJSONObject: ["auth": auth])
            return (response, payload)
        }

        let client = URLSessionAPIClient(
            configuration: APIConfiguration(baseURL: URL(string: "http://localhost:8080")!),
            session: session,
            tokenProvider: { "jwt-secret-token" }
        )

        struct Echo: Decodable { let auth: String }

        let authed: Echo = try await client.get("visitors", requiresAuth: true)
        #expect(authed.auth == "Bearer jwt-secret-token")

        let unauthed: Echo = try await client.get("health", requiresAuth: false)
        #expect(unauthed.auth == "none")
    }

    @Test func parsesServerErrorsAndTriggersUnauthorizedCallback() async throws {
        let id = UUID().uuidString
        defer { MockURLProtocol.unregister(id: id) }

        let session = MockURLProtocol.makeSession(id: id) { request in
            let status: Int
            let message: String
            switch request.url?.lastPathComponent {
            case "400": (status, message) = (400, "Invalid request")
            case "401": (status, message) = (401, "Invalid or expired token")
            case "403": (status, message) = (403, "Administrator role required")
            case "404": (status, message) = (404, "Resource not found")
            case "409": (status, message) = (409, "A record with those values already exists")
            default: (status, message) = (500, "Internal server error")
            }
            let response = HTTPURLResponse(url: request.url!, statusCode: status, httpVersion: nil, headerFields: nil)!
            let data = try JSONSerialization.data(withJSONObject: ["error": message])
            return (response, data)
        }

        var unauthorizedCount = 0
        let client = URLSessionAPIClient(
            configuration: APIConfiguration(baseURL: URL(string: "http://localhost:8080")!),
            session: session,
            tokenProvider: { "token" },
            onUnauthorized: { unauthorizedCount += 1 }
        )

        struct Empty: Decodable {}

        await #expect(throws: APIError.validationError("Invalid request")) {
            let _: Empty = try await client.get("400")
        }
        await #expect(throws: APIError.unauthorized("Invalid or expired token")) {
            let _: Empty = try await client.get("401", requiresAuth: true)
        }
        #expect(unauthorizedCount == 1)

        await #expect(throws: APIError.unauthorized("Invalid or expired token")) {
            let _: Empty = try await client.get("401", requiresAuth: false)
        }
        #expect(unauthorizedCount == 1)

        await #expect(throws: APIError.forbidden("Administrator role required")) {
            let _: Empty = try await client.get("403")
        }
        await #expect(throws: APIError.notFound("Resource not found")) {
            let _: Empty = try await client.get("404")
        }
        await #expect(throws: APIError.conflict("A record with those values already exists")) {
            let _: Empty = try await client.get("409")
        }
    }
}
