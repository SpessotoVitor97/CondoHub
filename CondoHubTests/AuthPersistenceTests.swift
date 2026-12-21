//
//  AuthPersistenceTests.swift
//  CondoHubTests
//

import Foundation
import Testing
@testable import CondoHub

@MainActor
struct AuthPersistenceTests {
    private nonisolated static let userID = UUID(uuidString: "aaaaaaaa-aaaa-aaaa-aaaa-aaaaaaaaaaaa")!
    private nonisolated static let apartmentID = UUID(uuidString: "bbbbbbbb-bbbb-bbbb-bbbb-bbbbbbbbbbbb")!

    private nonisolated static var sampleUserJSON: [String: Any] {
        [
            "id": userID.uuidString.lowercased(),
            "name": "Resident Demo",
            "email": "resident@condohub.example",
            "phone": "+55 11 98888-7777",
            "role": "resident",
            "apartmentId": apartmentID.uuidString.lowercased(),
            "isVerified": true,
            "isFaceIDEnabled": false
        ]
    }

    @Test func persistedSessionSkipsAuthOnSubsequentAppLaunches() async throws {
        let tokenStore = InMemoryTokenStore()
        let id = UUID().uuidString
        defer { MockURLProtocol.unregister(id: id) }

        let session = MockURLProtocol.makeSession(id: id) { request in
            #expect(request.url?.path == "/api/v1/auth/login")
            let response = HTTPURLResponse(url: request.url!, statusCode: 200, httpVersion: nil, headerFields: nil)!
            let payload = try JSONSerialization.data(withJSONObject: [
                "accessToken": "valid-jwt-token",
                "tokenType": "Bearer",
                "expiresIn": 3600,
                "user": Self.sampleUserJSON
            ])
            return (response, payload)
        }

        let client = URLSessionAPIClient(
            configuration: APIConfiguration(baseURL: URL(string: "http://localhost:8080")!),
            session: session,
            tokenProvider: { tokenStore.loadSession()?.accessToken }
        )
        let repo = APIUserRepository(apiClient: client, tokenStore: tokenStore)

        // First launch: unauthenticated
        let firstLaunchAuth = AuthService(userRepository: repo, tokenStore: tokenStore)
        #expect(firstLaunchAuth.isAuthenticated == false)

        // Sign in and complete onboarding
        _ = try await firstLaunchAuth.signIn(email: "resident@condohub.example", password: "CondoHubLocal123")
        firstLaunchAuth.completeAuthentication()
        #expect(firstLaunchAuth.isAuthenticated == true)
        #expect(tokenStore.loadSession()?.accessToken == "valid-jwt-token")

        // Second launch: new AuthService instance restores session immediately without showing auth
        let relaunchedAuth = AuthService(userRepository: repo, tokenStore: tokenStore)
        #expect(relaunchedAuth.isAuthenticated == true)
        #expect(relaunchedAuth.currentUser?.email == "resident@condohub.example")
        #expect(relaunchedAuth.currentUser?.apartmentId == Self.apartmentID)

        // Sign out clears persisted session so next launch requires auth again
        try await relaunchedAuth.signOut()
        let afterSignOutAuth = AuthService(userRepository: repo, tokenStore: tokenStore)
        #expect(afterSignOutAuth.isAuthenticated == false)
        #expect(afterSignOutAuth.currentUser == nil)
    }

    @Test func expiredTokenClearsSessionAndRequiresAuth() {
        let user = User(
            id: Self.userID,
            name: "Resident Demo",
            email: "resident@condohub.example",
            phone: "11999999999"
        )
        let expiredSession = PersistedAuthSession(
            accessToken: "expired-token",
            expiresAt: Date().addingTimeInterval(-60),
            user: PersistedUser(from: user)
        )
        let tokenStore = InMemoryTokenStore(session: expiredSession)

        let auth = AuthService(userRepository: MockUserRepository(), tokenStore: tokenStore)
        #expect(auth.isAuthenticated == false)
        #expect(auth.currentUser == nil)
        #expect(tokenStore.loadSession() == nil)
    }

    @Test func refreshSessionKeepsSessionOfflineAndLogsOutOn401() async throws {
        let user = User(
            id: Self.userID,
            name: "Resident Demo",
            email: "resident@condohub.example",
            phone: "11999999999"
        )
        let validSession = PersistedAuthSession(
            accessToken: "valid-token",
            expiresAt: Date().addingTimeInterval(3600),
            user: PersistedUser(from: user)
        )

        // Case 1: Offline network error -> keep persisted session active
        let offlineStore = InMemoryTokenStore(session: validSession)
        let offlineID = UUID().uuidString
        defer { MockURLProtocol.unregister(id: offlineID) }
        let offlineURLSession = MockURLProtocol.makeSession(id: offlineID) { _ in
            throw URLError(.notConnectedToInternet)
        }
        let offlineClient = URLSessionAPIClient(
            configuration: APIConfiguration(baseURL: URL(string: "http://localhost:8080")!),
            session: offlineURLSession,
            tokenProvider: { offlineStore.loadSession()?.accessToken }
        )
        let offlineRepo = APIUserRepository(apiClient: offlineClient, tokenStore: offlineStore)
        let offlineAuth = AuthService(userRepository: offlineRepo, tokenStore: offlineStore)
        await offlineAuth.refreshSessionIfNeeded()
        #expect(offlineAuth.isAuthenticated == true)
        #expect(offlineStore.loadSession() != nil)

        // Case 2: 401 Unauthorized -> sign out and clear stored session
        let revokedStore = InMemoryTokenStore(session: validSession)
        let revokedID = UUID().uuidString
        defer { MockURLProtocol.unregister(id: revokedID) }
        let revokedURLSession = MockURLProtocol.makeSession(id: revokedID) { request in
            let response = HTTPURLResponse(url: request.url!, statusCode: 401, httpVersion: nil, headerFields: nil)!
            let data = try JSONSerialization.data(withJSONObject: ["error": "Invalid or expired token"])
            return (response, data)
        }
        let revokedClient = URLSessionAPIClient(
            configuration: APIConfiguration(baseURL: URL(string: "http://localhost:8080")!),
            session: revokedURLSession,
            tokenProvider: { revokedStore.loadSession()?.accessToken }
        )
        let revokedRepo = APIUserRepository(apiClient: revokedClient, tokenStore: revokedStore)
        let revokedAuth = AuthService(userRepository: revokedRepo, tokenStore: revokedStore)
        await revokedAuth.refreshSessionIfNeeded()
        #expect(revokedAuth.isAuthenticated == false)
        #expect(revokedStore.loadSession() == nil)
    }

    @Test func apiSignUpReturnsAdminProvisionedError() async throws {
        let tokenStore = InMemoryTokenStore()
        let id = UUID().uuidString
        defer { MockURLProtocol.unregister(id: id) }
        let session = MockURLProtocol.makeSession(id: id) { _ in
            throw URLError(.badURL)
        }
        let client = URLSessionAPIClient(
            configuration: APIConfiguration(baseURL: URL(string: "http://localhost:8080")!),
            session: session,
            tokenProvider: { nil }
        )
        let repo = APIUserRepository(apiClient: client, tokenStore: tokenStore)

        await #expect(throws: APIError.self) {
            _ = try await repo.signUp(
                name: "Test",
                email: "test@condohub.example",
                phone: "11999999999",
                password: "Password123"
            )
        }
    }

    @Test func keychainTokenStorePersistsAndClearsSessionAndPIN() {
        let service = "com.condohub.tests.\(UUID().uuidString)"
        let store = KeychainTokenStore(service: service)
        defer {
            store.clearSession()
            store.clearPIN()
        }

        let user = User(
            id: Self.userID,
            name: "Keychain User",
            email: "keychain@condohub.example",
            phone: "11999999999",
            apartmentId: Self.apartmentID
        )
        let session = PersistedAuthSession(
            accessToken: "kc-token-123",
            expiresAt: Date(timeIntervalSince1970: 2_000_000_000),
            user: PersistedUser(from: user)
        )

        store.saveSession(session)
        store.savePIN("4321")

        #expect(store.loadSession() == session)
        #expect(store.loadPIN() == "4321")

        store.clearSession()
        store.clearPIN()

        #expect(store.loadSession() == nil)
        #expect(store.loadPIN() == nil)
    }

    @Test func signOutClearsCachedHomeViewModelData() async throws {
        let container = DependencyContainer(
            configuration: APIConfiguration(
                baseURL: URL(string: APIConfiguration.defaultBaseURLString)!,
                useMockData: true
            ),
            demoSessionStore: DemoSessionStore()
        )

        await container.homeCoordinatorViewModel.loadAllData()
        #expect(container.homeSummaryViewModel.userApartment != nil)
        #expect(!container.homeUpcomingViewModel.visitors.isEmpty)
        #expect(!container.homeDeliveriesViewModel.deliveries.isEmpty)

        try await container.authService.signOut()

        #expect(container.homeSummaryViewModel.userApartment == nil)
        #expect(container.homeSummaryViewModel.outstandingBalance == 0)
        #expect(container.homeSummaryViewModel.activeMaintenanceCount == 0)
        #expect(container.homeUpcomingViewModel.visitors.isEmpty)
        #expect(container.homeUpcomingViewModel.reservations.isEmpty)
        #expect(container.homeDeliveriesViewModel.deliveries.isEmpty)
        #expect(container.homeAnnouncementsViewModel.announcements.isEmpty)
        #expect(container.homeCoordinatorViewModel.unreadNotificationCount == 0)
        #expect(container.homeCoordinatorViewModel.hasLoaded == false)
    }

    @Test func refreshSessionClearsSessionWhenTokenExpiresWhileAppIsOpenEvenOffline() async {
        let tokenStore = InMemoryTokenStore()
        var currentTime = Date(timeIntervalSince1970: 1_800_000_000)
        let user = User(
            id: Self.userID,
            name: "Resident Demo",
            email: "resident@condohub.example",
            phone: "11999999999",
            apartmentId: Self.apartmentID
        )
        tokenStore.saveSession(PersistedAuthSession(
            accessToken: "expiring-token",
            expiresAt: currentTime.addingTimeInterval(3600),
            user: PersistedUser(from: user)
        ))

        let id = UUID().uuidString
        defer { MockURLProtocol.unregister(id: id) }
        let session = MockURLProtocol.makeSession(id: id) { _ in
            throw URLError(.notConnectedToInternet)
        }
        let client = URLSessionAPIClient(
            configuration: APIConfiguration(baseURL: URL(string: "http://localhost:8080")!),
            session: session,
            tokenProvider: { tokenStore.loadSession()?.accessToken }
        )

        let repo = APIUserRepository(apiClient: client, tokenStore: tokenStore)
        let authService = AuthService(
            userRepository: repo,
            tokenStore: tokenStore,
            now: { currentTime }
        )

        #expect(authService.isAuthenticated == true)

        // Advance clock past expiresAt while offline
        currentTime = currentTime.addingTimeInterval(3601)
        await authService.refreshSessionIfNeeded()

        #expect(authService.isAuthenticated == false)
        #expect(authService.currentUser == nil)
        #expect(tokenStore.loadSession() == nil)
    }
}
