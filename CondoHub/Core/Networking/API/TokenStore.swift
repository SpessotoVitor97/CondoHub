//
//  TokenStore.swift
//  CondoHub
//

import Foundation

struct PersistedUser: Codable, Equatable, Sendable {
    let id: UUID
    let name: String
    let email: String
    let phone: String
    let role: UserRole
    let avatar: String?
    let apartmentId: UUID?
    let isFaceIDEnabled: Bool

    init(from user: User) {
        self.id = user.id
        self.name = user.name
        self.email = user.email
        self.phone = user.phone
        self.role = user.role
        self.avatar = user.avatar
        self.apartmentId = user.apartmentId
        self.isFaceIDEnabled = user.isFaceIDEnabled
    }

    func toModel(pin: String? = nil) -> User {
        User(
            id: id,
            name: name,
            email: email,
            phone: phone,
            role: role,
            avatar: avatar,
            apartmentId: apartmentId,
            isFaceIDEnabled: isFaceIDEnabled,
            pin: pin
        )
    }
}

struct PersistedAuthSession: Codable, Equatable, Sendable {
    let accessToken: String
    let expiresAt: Date
    let user: PersistedUser

    func isExpired(asOf now: Date = Date()) -> Bool {
        expiresAt <= now
    }
}

protocol TokenStoreProtocol: AnyObject {
    func loadSession() -> PersistedAuthSession?
    func saveSession(_ session: PersistedAuthSession)
    func clearSession()
    func loadPIN() -> String?
    func savePIN(_ pin: String)
    func clearPIN()
}

final class InMemoryTokenStore: TokenStoreProtocol {
    private let lock = NSLock()
    private var session: PersistedAuthSession?
    private var pin: String?

    init(session: PersistedAuthSession? = nil, pin: String? = nil) {
        self.session = session
        self.pin = pin
    }

    func loadSession() -> PersistedAuthSession? {
        lock.lock()
        defer { lock.unlock() }
        return session
    }

    func saveSession(_ session: PersistedAuthSession) {
        lock.lock()
        defer { lock.unlock() }
        self.session = session
    }

    func clearSession() {
        lock.lock()
        defer { lock.unlock() }
        session = nil
    }

    func loadPIN() -> String? {
        lock.lock()
        defer { lock.unlock() }
        return pin
    }

    func savePIN(_ pin: String) {
        lock.lock()
        defer { lock.unlock() }
        self.pin = pin
    }

    func clearPIN() {
        lock.lock()
        defer { lock.unlock() }
        pin = nil
    }
}
