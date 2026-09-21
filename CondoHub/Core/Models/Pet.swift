//
//  Pet.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation
import SwiftData

@Model
final class Pet {
    var id: UUID
    var name: String
    var species: String
    var apartmentId: UUID?
    
    init(id: UUID = UUID(), name: String, species: String, apartmentId: UUID? = nil) {
        self.id = id
        self.name = name
        self.species = species
        self.apartmentId = apartmentId
    }
}
