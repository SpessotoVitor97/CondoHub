//
//  DeliveryRepository.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation

protocol DeliveryRepositoryProtocol {
    func getDeliveries() async throws -> [Delivery]
    func getDelivery(id: UUID) async throws -> Delivery
    func createDelivery(_ delivery: Delivery) async throws -> Delivery
    func markAsPickedUp(id: UUID) async throws -> Delivery
    func getRecentDeliveries() async throws -> [Delivery]
}

class MockDeliveryRepository: DeliveryRepositoryProtocol {
    private let remoteDataSource: DeliveryRemoteDataSourceProtocol
    private let demoSessionStore: DemoSessionStore?
    private var localDeliveries: [Delivery] = []
    private var hasLoaded = false
    
    init(
        remoteDataSource: DeliveryRemoteDataSourceProtocol = DeliveryRemoteDataSource(),
        demoSessionStore: DemoSessionStore? = nil
    ) {
        self.remoteDataSource = remoteDataSource
        self.demoSessionStore = demoSessionStore
    }
    
    func getDeliveries() async throws -> [Delivery] {
        if let demoSessionStore {
            return demoSessionStore.deliveries
        }
        if !hasLoaded {
            localDeliveries = try await remoteDataSource.fetchDeliveries()
            hasLoaded = true
        }
        return localDeliveries
    }
    
    func getDelivery(id: UUID) async throws -> Delivery {
        let deliveries = try await getDeliveries()
        guard let delivery = deliveries.first(where: { $0.id == id }) else {
            throw NSError(domain: "DeliveryRepository", code: 404, userInfo: [NSLocalizedDescriptionKey: "Delivery not found"])
        }
        return delivery
    }
    
    func createDelivery(_ delivery: Delivery) async throws -> Delivery {
        _ = try await getDeliveries()
        if let demoSessionStore {
            demoSessionStore.deliveries.insert(delivery, at: 0)
        } else {
            localDeliveries.insert(delivery, at: 0)
        }
        return delivery
    }
    
    func markAsPickedUp(id: UUID) async throws -> Delivery {
        let deliveries = try await getDeliveries()
        guard let index = deliveries.firstIndex(where: { $0.id == id }) else {
            throw NSError(domain: "DeliveryRepository", code: 404, userInfo: [NSLocalizedDescriptionKey: "Delivery not found"])
        }
        let delivery: Delivery
        if let demoSessionStore {
            delivery = demoSessionStore.deliveries[index]
        } else {
            delivery = localDeliveries[index]
        }
        delivery.status = .pickedUp
        delivery.pickupAt = Date()
        return delivery
    }
    
    func getRecentDeliveries() async throws -> [Delivery] {
        let deliveries = try await getDeliveries()
        let weekAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date())!
        return deliveries.filter { $0.receivedAt >= weekAgo }
    }
}
