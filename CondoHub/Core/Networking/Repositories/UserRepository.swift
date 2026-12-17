//
//  UserRepository.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation

protocol UserRepositoryProtocol {
    func getCurrentUser() async throws -> User
    func signIn(email: String, password: String) async throws -> User
    func signUp(name: String, email: String, phone: String, password: String) async throws -> User
    func signOut() async throws
    func updateProfile(user: User) async throws -> User
    func enableFaceID(user: User) async throws -> User
    func setPIN(user: User, pin: String) async throws -> User
}

class MockUserRepository: UserRepositoryProtocol {
    private var currentUser: User?
    private let demoSessionStore: DemoSessionStore?
    
    init(demoSessionStore: DemoSessionStore? = nil) {
        self.demoSessionStore = demoSessionStore
        self.currentUser = demoSessionStore?.currentUser ?? MockDataFactory.createMockUser()
    }
    
    func getCurrentUser() async throws -> User {
        guard let user = currentUser else {
            throw NSError(domain: "UserRepository", code: 401, userInfo: [NSLocalizedDescriptionKey: "No authenticated user"])
        }
        return user
    }
    
    func signIn(email: String, password: String) async throws -> User {
        // Demo account check
        if email == "resident@condohub.app" && password == "Demo1234" {
            let user = demoSessionStore?.currentUser ?? currentUser ?? MockDataFactory.createMockUser()
            currentUser = user
            return user
        }
        
        throw NSError(domain: "UserRepository", code: 401, userInfo: [NSLocalizedDescriptionKey: "Invalid credentials"])
    }
    
    func signUp(name: String, email: String, phone: String, password: String) async throws -> User {
        let newUser = User(
            name: name,
            email: email,
            phone: phone,
            role: .resident
        )
        currentUser = newUser
        return newUser
    }
    
    func signOut() async throws {
        currentUser = nil
    }

    func restoreDemoUser(_ user: User) {
        currentUser = user
    }
    
    func updateProfile(user: User) async throws -> User {
        currentUser = user
        return user
    }
    
    func enableFaceID(user: User) async throws -> User {
        var updatedUser = user
        updatedUser.isFaceIDEnabled = true
        currentUser = updatedUser
        return updatedUser
    }
    
    func setPIN(user: User, pin: String) async throws -> User {
        var updatedUser = user
        updatedUser.pin = pin
        currentUser = updatedUser
        return updatedUser
    }
}
