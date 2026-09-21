//
//  HouseholdMember.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation
import SwiftData

@Model
final class HouseholdMember {
    var id: UUID
    var name: String
    var relationship: String
    var apartmentId: UUID?
    
    init(id: UUID = UUID(), name: String, relationship: String, apartmentId: UUID? = nil) {
        self.id = id
        self.name = name
        self.relationship = relationship
        self.apartmentId = apartmentId
    }
}
