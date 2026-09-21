//
//  ApartmentRepository.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation

protocol ApartmentRepositoryProtocol {
    func getApartment(id: UUID) async throws -> Apartment
    func getApartmentByUser(userId: UUID) async throws -> Apartment
    func updateApartment(_ apartment: Apartment) async throws -> Apartment
}

class MockApartmentRepository: ApartmentRepositoryProtocol {
    private var apartments: [UUID: Apartment] = [:]
    
    init() {
        // Initialize with demo apartment from MockDataFactory
        let demoApartment = MockDataFactory.createMockApartment()
        apartments[demoApartment.id] = demoApartment
    }
    
    func getApartment(id: UUID) async throws -> Apartment {
        guard let apartment = apartments[id] else {
            throw NSError(domain: "ApartmentRepository", code: 404, userInfo: [NSLocalizedDescriptionKey: "Apartment not found"])
        }
        return apartment
    }
    
    func getApartmentByUser(userId: UUID) async throws -> Apartment {
        // For demo, return the first apartment
        guard let apartment = apartments.values.first else {
            throw NSError(domain: "ApartmentRepository", code: 404, userInfo: [NSLocalizedDescriptionKey: "No apartment found"])
        }
        return apartment
    }
    
    func updateApartment(_ apartment: Apartment) async throws -> Apartment {
        apartments[apartment.id] = apartment
        return apartment
    }
}
