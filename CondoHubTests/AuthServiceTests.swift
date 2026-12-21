import Foundation
import Testing
@testable import CondoHub

@MainActor
struct AuthServiceTests {
    @Test func signInWaitsForOnboardingBeforeOpeningTheApp() async throws {
        let service = MockAuthService()

        let user = try await service.signIn(email: "resident@condohub.app", password: "Demo1234")

        #expect(service.currentUser?.id == user.id)
        #expect(service.isAuthenticated == false)

        service.completeAuthentication()

        #expect(service.isAuthenticated)
    }

    @Test func signUpWaitsForOnboardingBeforeOpeningTheApp() async throws {
        let service = MockAuthService()

        let user = try await service.signUp(
            name: "Ana Demo",
            email: "ana@condohub.app",
            phone: "+55 11 90000-0000",
            password: "Demo1234"
        )

        #expect(service.currentUser?.id == user.id)
        #expect(service.isAuthenticated == false)

        service.completeAuthentication()

        #expect(service.isAuthenticated)
    }

    @Test func completionRequiresAcceptedCredentials() async throws {
        let service = MockAuthService()

        await #expect(throws: (any Error).self) {
            try await service.signIn(email: "resident@condohub.app", password: "wrong")
        }
        service.completeAuthentication()

        #expect(service.currentUser == nil)
        #expect(service.isAuthenticated == false)
    }

    @Test func signOutClosesTheSession() async throws {
        let service = MockAuthService(isAuthenticated: true)

        try await service.signOut()
        service.completeAuthentication()

        #expect(service.currentUser == nil)
        #expect(service.isAuthenticated == false)
    }
}
