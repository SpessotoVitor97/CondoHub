//
//  Vehicle.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation
import SwiftData

@Model
final class Vehicle {
    var id: UUID
    var licensePlate: String
    var model: String
    var color: String
    var parkingSpace: String?
    var apartmentId: UUID?
    
    init(id: UUID = UUID(), licensePlate: String, model: String, color: String, parkingSpace: String? = nil, apartmentId: UUID? = nil) {
        self.id = id
        self.licensePlate = licensePlate
        self.model = model
        self.color = color
        self.parkingSpace = parkingSpace
        self.apartmentId = apartmentId
    }
}
