//
//  Apartment.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation
import SwiftData

@Model
final class Apartment {
    var id: UUID
    var number: String
    var building: String
    var floor: Int
    var parkingSpaces: [String]
    var storageUnit: String?
    
    @Relationship(deleteRule: .cascade)
    var householdMembers: [HouseholdMember]?
    
    @Relationship(deleteRule: .cascade)
    var pets: [Pet]?
    
    @Relationship(deleteRule: .cascade)
    var vehicles: [Vehicle]?
    
    init(id: UUID = UUID(), number: String, building: String, floor: Int, parkingSpaces: [String] = [], storageUnit: String? = nil) {
        self.id = id
        self.number = number
        self.building = building
        self.floor = floor
        self.parkingSpaces = parkingSpaces
        self.storageUnit = storageUnit
    }
}
