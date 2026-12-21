//
//  AuthService.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation
import LocalAuthentication
import SwiftUI
import Combine

class AuthService: ObservableObject, AuthServiceProtocol {
    @Published var isAuthenticated: Bool = false
    @Published var currentUser: User?
    var onSessionCleared: (@MainActor () -> Void)?

    private let userRepository: UserRepositoryProtocol
    private let tokenStore: TokenStoreProtocol
    private let now: () -> Date
    private let shouldRefreshFromServer: Bool
    private var expirationTask: Task<Void, Never>?

    init(
        userRepository: UserRepositoryProtocol,
        tokenStore: TokenStoreProtocol = KeychainTokenStore(),
        isAuthenticated: Bool? = nil,
        currentUser: User? = nil,
        shouldRefreshFromServer: Bool = true,
        now: @escaping () -> Date = Date.init
    ) {
        self.userRepository = userRepository
        self.tokenStore = tokenStore
        self.shouldRefreshFromServer = shouldRefreshFromServer
        self.now = now

        if let explicitAuth = isAuthenticated {
            self.isAuthenticated = explicitAuth
            self.currentUser = explicitAuth ? currentUser : nil
        } else if let persisted = tokenStore.loadSession() {
            if persisted.isExpired(asOf: now()) {
                tokenStore.clearSession()
                self.isAuthenticated = false
                self.currentUser = nil
            } else {
                self.currentUser = persisted.user.toModel(pin: tokenStore.loadPIN())
                self.isAuthenticated = true
                scheduleExpirationCheck(for: persisted)
            }
        } else {
            self.isAuthenticated = false
            self.currentUser = nil
        }
    }

    @MainActor
    func signIn(email: String, password: String) async throws -> User {
        let user = try await userRepository.signIn(email: email, password: password)
        currentUser = user
        if let persisted = tokenStore.loadSession() {
            scheduleExpirationCheck(for: persisted)
        }
        return user
    }

    @MainActor
    func signUp(name: String, email: String, phone: String, password: String) async throws -> User {
        let user = try await userRepository.signUp(name: name, email: email, phone: phone, password: password)
        currentUser = user
        return user
    }

    @MainActor
    func completeAuthentication() {
        guard currentUser != nil else { return }
        isAuthenticated = true
    }

    @MainActor
    func signOut() async throws {
        expirationTask?.cancel()
        expirationTask = nil
        try await userRepository.signOut()
        tokenStore.clearSession()
        tokenStore.clearPIN()
        currentUser = nil
        isAuthenticated = false
        onSessionCleared?()
    }

    @MainActor
    func handleUnauthorized() {
        expirationTask?.cancel()
        expirationTask = nil
        tokenStore.clearSession()
        currentUser = nil
        isAuthenticated = false
        onSessionCleared?()
    }

    @MainActor
    func refreshSessionIfNeeded() async {
        guard isAuthenticated else { return }
        let requestToken = tokenStore.loadSession()?.accessToken
        if let persisted = tokenStore.loadSession(), persisted.isExpired(asOf: now()) {
            handleUnauthorized()
            return
        }
        guard shouldRefreshFromServer else { return }
        do {
            let freshUser = try await userRepository.getCurrentUser()
            guard tokenStore.loadSession()?.accessToken == requestToken else { return }
            currentUser = freshUser
        } catch let apiError as APIError {
            if case .unauthorized = apiError,
               tokenStore.loadSession()?.accessToken == requestToken {
                handleUnauthorized()
            }
        } catch {
            // Keep persisted session active when offline or backend is temporarily unreachable
        }
    }

    private func scheduleExpirationCheck(for session: PersistedAuthSession) {
        expirationTask?.cancel()
        let remaining = session.expiresAt.timeIntervalSince(now())
        guard remaining > 0 else {
            Task { @MainActor [weak self] in
                self?.handleUnauthorized()
            }
            return
        }
        expirationTask = Task { [weak self] in
            let clamped = min(remaining, 86_400 * 365)
            try? await Task.sleep(nanoseconds: UInt64(clamped * 1_000_000_000))
            guard !Task.isCancelled else { return }
            await MainActor.run {
                self?.handleUnauthorized()
            }
        }
    }

    @MainActor
    func restoreDemoSession(user: User) {
        currentUser = user
        isAuthenticated = true
        tokenStore.clearPIN()
    }

    nonisolated func authenticateWithFaceID() async throws -> Bool {
        let context = LAContext()
        var error: NSError?

        if context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) {
            return try await context.evaluatePolicy(
                .deviceOwnerAuthenticationWithBiometrics,
                localizedReason: "Autenticar para acessar o CondoHub"
            )
        }

        throw NSError(domain: "AuthService", code: -1, userInfo: [NSLocalizedDescriptionKey: "Face ID não disponível"])
    }

    @MainActor
    func setPIN(_ pin: String) async throws {
        guard pin.count == 4, pin.allSatisfy({ $0.isNumber }) else {
            throw NSError(domain: "AuthService", code: -1, userInfo: [NSLocalizedDescriptionKey: "PIN deve ter 4 dígitos"])
        }
        tokenStore.savePIN(pin)
        if let user = currentUser {
            currentUser = try await userRepository.setPIN(user: user, pin: pin)
        }
    }

    func verifyPIN(_ pin: String) async throws -> Bool {
        return pin == tokenStore.loadPIN()
    }
}

final class MockAuthService: AuthService {
    init(
        userRepository: UserRepositoryProtocol = MockUserRepository(),
        isAuthenticated: Bool = false,
        currentUser: User? = nil
    ) {
        super.init(
            userRepository: userRepository,
            tokenStore: InMemoryTokenStore(),
            isAuthenticated: isAuthenticated,
            currentUser: isAuthenticated ? (currentUser ?? MockDataFactory.createMockUser()) : nil,
            shouldRefreshFromServer: false
        )
    }
}
