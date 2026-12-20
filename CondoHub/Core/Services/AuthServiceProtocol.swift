//
//  AuthServiceProtocol.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation

/// Protocol for authentication service
/// Follows Dependency Inversion Principle: defines abstraction for authentication
protocol AuthServiceProtocol {
    var isAuthenticated: Bool { get }
    var currentUser: User? { get }
    
    func signIn(email: String, password: String) async throws -> User
    func signUp(name: String, email: String, phone: String, password: String) async throws -> User
    func completeAuthentication()
    func signOut() async throws
    func authenticateWithFaceID() async throws -> Bool
    func setPIN(_ pin: String) async throws
    func verifyPIN(_ pin: String) async throws -> Bool
}