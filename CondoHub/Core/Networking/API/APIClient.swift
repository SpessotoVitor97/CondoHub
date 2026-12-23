//
//  APIClient.swift
//  CondoHub
//

import Foundation

enum HTTPMethod: String {
    case get = "GET"
    case post = "POST"
    case patch = "PATCH"
    case put = "PUT"
    case delete = "DELETE"
}

protocol APIClientProtocol {
    func request<Response: Decodable>(
        _ method: HTTPMethod,
        path: String,
        queryItems: [URLQueryItem],
        requiresAuth: Bool
    ) async throws -> Response

    func request<Body: Encodable, Response: Decodable>(
        _ method: HTTPMethod,
        path: String,
        queryItems: [URLQueryItem],
        body: Body,
        requiresAuth: Bool
    ) async throws -> Response

    func requestEmpty(
        _ method: HTTPMethod,
        path: String,
        queryItems: [URLQueryItem],
        requiresAuth: Bool
    ) async throws

    func requestEmpty<Body: Encodable>(
        _ method: HTTPMethod,
        path: String,
        queryItems: [URLQueryItem],
        body: Body,
        requiresAuth: Bool
    ) async throws
}

extension APIClientProtocol {
    func get<Response: Decodable>(
        _ path: String,
        queryItems: [URLQueryItem] = [],
        requiresAuth: Bool = true
    ) async throws -> Response {
        try await request(.get, path: path, queryItems: queryItems, requiresAuth: requiresAuth)
    }

    func getAllPages<Item: Decodable>(
        _ path: String,
        queryItems: [URLQueryItem] = [],
        pageSize: Int = 100,
        maxPages: Int = 50,
        requiresAuth: Bool = true
    ) async throws -> [Item] {
        var allItems: [Item] = []
        var offset = 0
        for _ in 0..<maxPages {
            let pageQuery = queryItems + [
                URLQueryItem(name: "limit", value: String(pageSize)),
                URLQueryItem(name: "offset", value: String(offset))
            ]
            let page: [Item] = try await get(path, queryItems: pageQuery, requiresAuth: requiresAuth)
            allItems.append(contentsOf: page)
            if page.count < pageSize {
                break
            }
            offset += pageSize
        }
        return allItems
    }

    func post<Body: Encodable, Response: Decodable>(
        _ path: String,
        body: Body,
        queryItems: [URLQueryItem] = [],
        requiresAuth: Bool = true
    ) async throws -> Response {
        try await request(.post, path: path, queryItems: queryItems, body: body, requiresAuth: requiresAuth)
    }

    func patch<Body: Encodable, Response: Decodable>(
        _ path: String,
        body: Body,
        queryItems: [URLQueryItem] = [],
        requiresAuth: Bool = true
    ) async throws -> Response {
        try await request(.patch, path: path, queryItems: queryItems, body: body, requiresAuth: requiresAuth)
    }

    func putEmpty(
        _ path: String,
        queryItems: [URLQueryItem] = [],
        requiresAuth: Bool = true
    ) async throws {
        try await requestEmpty(.put, path: path, queryItems: queryItems, requiresAuth: requiresAuth)
    }

    func deleteEmpty(
        _ path: String,
        queryItems: [URLQueryItem] = [],
        requiresAuth: Bool = true
    ) async throws {
        try await requestEmpty(.delete, path: path, queryItems: queryItems, requiresAuth: requiresAuth)
    }
}

private struct APIErrorPayload: Decodable {
    let error: String?
}

final class URLSessionAPIClient: APIClientProtocol {
    private let configuration: APIConfiguration
    private let session: URLSession
    private let tokenProvider: () -> String?
    private let encoder: JSONEncoder
    private let decoder: JSONDecoder
    var onUnauthorized: (() -> Void)?

    init(
        configuration: APIConfiguration = .current,
        session: URLSession = .shared,
        tokenProvider: @escaping () -> String?,
        onUnauthorized: (() -> Void)? = nil
    ) {
        self.configuration = configuration
        self.session = session
        self.tokenProvider = tokenProvider
        self.onUnauthorized = onUnauthorized
        self.encoder = JSONEncoder()
        self.decoder = JSONDecoder()
    }

    func request<Response: Decodable>(
        _ method: HTTPMethod,
        path: String,
        queryItems: [URLQueryItem],
        requiresAuth: Bool
    ) async throws -> Response {
        let request = try buildRequest(method: method, path: path, queryItems: queryItems, bodyData: nil, requiresAuth: requiresAuth)
        let data = try await execute(request, requiresAuth: requiresAuth)
        return try decode(Response.self, from: data)
    }

    func request<Body: Encodable, Response: Decodable>(
        _ method: HTTPMethod,
        path: String,
        queryItems: [URLQueryItem],
        body: Body,
        requiresAuth: Bool
    ) async throws -> Response {
        let bodyData = try encoder.encode(body)
        let request = try buildRequest(method: method, path: path, queryItems: queryItems, bodyData: bodyData, requiresAuth: requiresAuth)
        let data = try await execute(request, requiresAuth: requiresAuth)
        return try decode(Response.self, from: data)
    }

    func requestEmpty(
        _ method: HTTPMethod,
        path: String,
        queryItems: [URLQueryItem],
        requiresAuth: Bool
    ) async throws {
        let request = try buildRequest(method: method, path: path, queryItems: queryItems, bodyData: nil, requiresAuth: requiresAuth)
        _ = try await execute(request, requiresAuth: requiresAuth)
    }

    func requestEmpty<Body: Encodable>(
        _ method: HTTPMethod,
        path: String,
        queryItems: [URLQueryItem],
        body: Body,
        requiresAuth: Bool
    ) async throws {
        let bodyData = try encoder.encode(body)
        let request = try buildRequest(method: method, path: path, queryItems: queryItems, bodyData: bodyData, requiresAuth: requiresAuth)
        _ = try await execute(request, requiresAuth: requiresAuth)
    }

    private func buildRequest(
        method: HTTPMethod,
        path: String,
        queryItems: [URLQueryItem],
        bodyData: Data?,
        requiresAuth: Bool
    ) throws -> URLRequest {
        let cleanPath = path.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        let endpointURL = cleanPath.isEmpty
            ? configuration.apiV1BaseURL
            : configuration.apiV1BaseURL.appendingPathComponent(cleanPath)

        guard var components = URLComponents(url: endpointURL, resolvingAgainstBaseURL: false) else {
            throw APIError.invalidURL
        }
        if !queryItems.isEmpty {
            components.queryItems = queryItems
            components.percentEncodedQuery = components.percentEncodedQuery?.replacingOccurrences(of: "+", with: "%2B")
        }
        guard let url = components.url else {
            throw APIError.invalidURL
        }

        var request = URLRequest(url: url)
        request.httpMethod = method.rawValue
        request.setValue("application/json", forHTTPHeaderField: "Accept")
        if let bodyData {
            request.httpBody = bodyData
            request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        }
        if requiresAuth, let token = tokenProvider(), !token.isEmpty {
            request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        }
        return request
    }

    private func execute(_ request: URLRequest, requiresAuth: Bool) async throws -> Data {
        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.data(for: request)
        } catch {
            throw APIError.networkError(error.localizedDescription)
        }

        guard let httpResponse = response as? HTTPURLResponse else {
            throw APIError.networkError("Resposta HTTP inválida.")
        }

        guard (200..<300).contains(httpResponse.statusCode) else {
            let serverMessage = (try? decoder.decode(APIErrorPayload.self, from: data))?.error
            switch httpResponse.statusCode {
            case 400:
                throw APIError.validationError(serverMessage)
            case 401:
                if requiresAuth {
                    onUnauthorized?()
                }
                throw APIError.unauthorized(serverMessage)
            case 403:
                throw APIError.forbidden(serverMessage)
            case 404:
                throw APIError.notFound(serverMessage)
            case 409:
                throw APIError.conflict(serverMessage)
            default:
                throw APIError.httpError(statusCode: httpResponse.statusCode, message: serverMessage)
            }
        }

        return data
    }

    private func decode<Response: Decodable>(_ type: Response.Type, from data: Data) throws -> Response {
        do {
            return try decoder.decode(type, from: data)
        } catch {
            throw APIError.decodingError(error.localizedDescription)
        }
    }
}
