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
        let task: Task<TimeZone?, Never>
        if let lookup, lookup.token == token {
            task = lookup.task
        } else {
            task = Task { [apiClient] in
                let settings: Settings? = try? await apiClient.get("condo/settings")
                return settings.flatMap { TimeZone(identifier: $0.timeZone) }
            }
            lookup = (token, task)
        }
        let zone = await task.value
        if zone == nil, lookup?.task == task {
            lookup = nil
        }
        return tokenProvider() == token ? (zone ?? .current) : .current
    }

    func clear() {
        lookup?.task.cancel()
        lookup = nil
    }
}
