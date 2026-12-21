//
//  APIConfiguration.swift
//  CondoHub
//

import Foundation

struct APIConfiguration: Sendable, Equatable {
    static let defaultBaseURLString = "http://localhost:8080"

    let baseURL: URL
    let useMockData: Bool

    init(baseURL: URL, useMockData: Bool = false) {
        self.baseURL = baseURL
        self.useMockData = useMockData
    }

    var apiV1BaseURL: URL {
        let trimmed = baseURL.absoluteString.trimmingCharacters(in: CharacterSet(charactersIn: "/"))
        if trimmed.hasSuffix("/api/v1") {
            return URL(string: trimmed) ?? baseURL
        }
        return URL(string: "\(trimmed)/api/v1") ?? baseURL.appendingPathComponent("api").appendingPathComponent("v1")
    }

    static func resolve(
        environment: [String: String] = ProcessInfo.processInfo.environment,
        arguments: [String] = ProcessInfo.processInfo.arguments,
        bundle: Bundle = .main
    ) -> APIConfiguration {
        let mockEnv = environment["CONDOHUB_USE_MOCK_API"]?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let useMockData = arguments.contains("--mock-api")
            || mockEnv == "1"
            || mockEnv == "true"
            || mockEnv == "yes"

        let envURLString = environment["CONDOHUB_API_BASE_URL"]?.trimmingCharacters(in: .whitespacesAndNewlines)
        let plistURLString = (bundle.object(forInfoDictionaryKey: "CondoHubAPIBaseURL") as? String)?
            .trimmingCharacters(in: .whitespacesAndNewlines)

        let rawURL = [envURLString, plistURLString, defaultBaseURLString]
            .compactMap { $0 }
            .first(where: { !$0.isEmpty }) ?? defaultBaseURLString

        let resolvedURL = URL(string: rawURL) ?? URL(string: defaultBaseURLString)!
        return APIConfiguration(baseURL: resolvedURL, useMockData: useMockData)
    }

    static var current: APIConfiguration {
        resolve()
    }
}
