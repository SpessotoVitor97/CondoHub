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

class MockAuthService: ObservableObject, AuthServiceProtocol {
    @Published var isAuthenticated: Bool = false
    @Published var currentUser: User?
    private var storedPIN: String?
    
    private let userRepository: UserRepositoryProtocol
    
    init(
        userRepository: UserRepositoryProtocol = MockUserRepository(),
        isAuthenticated: Bool = false,
        currentUser: User? = nil
    ) {
        self.userRepository = userRepository
        self.isAuthenticated = isAuthenticated
        self.currentUser = isAuthenticated ? (currentUser ?? MockDataFactory.createMockUser()) : nil
    }
    
    func signIn(email: String, password: String) async throws -> User {
        let user = try await userRepository.signIn(email: email, password: password)
        currentUser = user
        return user
    }
    
    func signUp(name: String, email: String, phone: String, password: String) async throws -> User {
        let user = try await userRepository.signUp(name: name, email: email, phone: phone, password: password)
        currentUser = user
        return user
    }
    
    func completeAuthentication() {
        guard currentUser != nil else { return }
        isAuthenticated = true
    }

    func signOut() async throws {
        try await userRepository.signOut()
        currentUser = nil
        isAuthenticated = false
        storedPIN = nil
    }

    func restoreDemoSession(user: User) {
        currentUser = user
        isAuthenticated = true
        storedPIN = nil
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
    
    func setPIN(_ pin: String) async throws {
        guard pin.count == 4, pin.allSatisfy({ $0.isNumber }) else {
            throw NSError(domain: "AuthService", code: -1, userInfo: [NSLocalizedDescriptionKey: "PIN deve ter 4 dígitos"])
        }
        storedPIN = pin
        if let user = currentUser {
            currentUser = try await userRepository.setPIN(user: user, pin: pin)
        }
    }
    
    func verifyPIN(_ pin: String) async throws -> Bool {
        return pin == storedPIN
    }
}
