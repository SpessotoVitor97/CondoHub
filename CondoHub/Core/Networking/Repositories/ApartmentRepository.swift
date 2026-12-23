//
//  ApartmentRepository.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation

protocol ApartmentRepositoryProtocol {
    func searchApartments(query: String) async throws -> [Apartment]
    func getApartment(id: UUID) async throws -> Apartment
    func getApartmentByUser(userId: UUID) async throws -> Apartment
    func updateApartment(_ apartment: Apartment) async throws -> Apartment
}

extension ApartmentRepositoryProtocol {
    func searchApartments(query: String) async throws -> [Apartment] {
        []
    }
}

class MockApartmentRepository: ApartmentRepositoryProtocol {
    private var apartments: [UUID: Apartment] = [:]
    private let demoSessionStore: DemoSessionStore?
    
    init(demoSessionStore: DemoSessionStore? = nil) {
        self.demoSessionStore = demoSessionStore
        let demoApartment = demoSessionStore?.apartment ?? MockDataFactory.createMockApartment()
        apartments[demoApartment.id] = demoApartment
    }
    
    func getApartment(id: UUID) async throws -> Apartment {
        if let apartment = demoSessionStore?.apartment, apartment.id == id {
            return apartment
        }
        guard let apartment = apartments[id] else {
            throw NSError(domain: "ApartmentRepository", code: 404, userInfo: [NSLocalizedDescriptionKey: "Apartment not found"])
        }
        return apartment
    }
    
    func getApartmentByUser(userId: UUID) async throws -> Apartment {
        if let apartment = demoSessionStore?.apartment {
            return apartment
        }
        guard let apartment = apartments.values.first else {
            throw NSError(domain: "ApartmentRepository", code: 404, userInfo: [NSLocalizedDescriptionKey: "No apartment found"])
        }
        return apartment
    }
    
    func updateApartment(_ apartment: Apartment) async throws -> Apartment {
        if demoSessionStore != nil {
            demoSessionStore?.apartment = apartment
        }
        apartments[apartment.id] = apartment
        return apartment
    }
}
