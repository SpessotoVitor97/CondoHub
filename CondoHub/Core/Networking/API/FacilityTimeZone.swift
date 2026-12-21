import Foundation

final class FacilityTimeZone {
    private struct Settings: Decodable {
        let timeZone: String
    }

    private let apiClient: APIClientProtocol
    private let tokenProvider: () -> String?
    private var lookup: (token: String, task: Task<TimeZone?, Never>)?

    init(apiClient: APIClientProtocol, tokenProvider: @escaping () -> String?) {
        self.apiClient = apiClient
        self.tokenProvider = tokenProvider
    }

    func resolve() async -> TimeZone {
        guard let token = tokenProvider() else { return .current }
        if lookup?.token != token {
            lookup = (token, Task { [apiClient] in
                let settings: Settings? = try? await apiClient.get("condo/settings")
                return settings.flatMap { TimeZone(identifier: $0.timeZone) }
            })
        }
        let zone = await lookup?.task.value
        return tokenProvider() == token ? (zone ?? .current) : .current
    }

    func clear() {
        lookup?.task.cancel()
        lookup = nil
    }
}
