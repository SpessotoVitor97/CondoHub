//
//  User.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation
import SwiftData

// DTO for JSON decoding
struct UserDTO: Codable {
    let id: UUID
    let name: String
    let email: String
    let phone: String
    let apartmentId: String
    let isVerified: Bool
    let profilePicture: String?
    
    enum CodingKeys: String, CodingKey {
        case id, name, email, phone, apartmentId, isVerified, profilePicture
    }
    
    func toModel() -> User {
        let apartmentUUID = UUID(uuidString: apartmentId) ?? UUID()
        return User(
            id: id,
            name: name,
            email: email,
            phone: phone,
            role: .resident,
            avatar: profilePicture,
            apartmentId: apartmentUUID,
            isFaceIDEnabled: false,
            pin: nil
        )
    }
}

@Model
final class User {
    var id: UUID
    var name: String
    var email: String
    var phone: String
    var role: UserRole
    var avatar: String?
    var apartmentId: UUID?
    var isFaceIDEnabled: Bool
    var pin: String?
    
    init(id: UUID = UUID(), name: String, email: String, phone: String, role: UserRole = .resident, avatar: String? = nil, apartmentId: UUID? = nil, isFaceIDEnabled: Bool = false, pin: String? = nil) {
        self.id = id
        self.name = name
        self.email = email
        self.phone = phone
        self.role = role
        self.avatar = avatar
        self.apartmentId = apartmentId
        self.isFaceIDEnabled = isFaceIDEnabled
        self.pin = pin
    }
}

enum UserRole: String, Codable, CaseIterable {
    case resident = "resident"
    case staff = "staff"
    case administrator = "administrator"
    
    var displayName: String {
        switch self {
        case .resident: return "Morador"
        case .staff: return "Funcionário"
        case .administrator: return "Administrador"
        }
    }
}
