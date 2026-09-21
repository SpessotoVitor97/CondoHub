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
    private var localDeliveries: [Delivery] = []
    
    init(remoteDataSource: DeliveryRemoteDataSourceProtocol = DeliveryRemoteDataSource()) {
        self.remoteDataSource = remoteDataSource
    }
    
    func getDeliveries() async throws -> [Delivery] {
        let remoteDeliveries = try await remoteDataSource.fetchDeliveries()
        localDeliveries = remoteDeliveries
        return localDeliveries
    }
    
    func getDelivery(id: UUID) async throws -> Delivery {
        guard let delivery = localDeliveries.first(where: { $0.id == id }) else {
            throw NSError(domain: "DeliveryRepository", code: 404, userInfo: [NSLocalizedDescriptionKey: "Delivery not found"])
        }
        return delivery
    }
    
    func createDelivery(_ delivery: Delivery) async throws -> Delivery {
        localDeliveries.append(delivery)
        return delivery
    }
    
    func markAsPickedUp(id: UUID) async throws -> Delivery {
        guard let index = localDeliveries.firstIndex(where: { $0.id == id }) else {
            throw NSError(domain: "DeliveryRepository", code: 404, userInfo: [NSLocalizedDescriptionKey: "Delivery not found"])
        }
        localDeliveries[index].status = .pickedUp
        localDeliveries[index].pickupAt = Date()
        return localDeliveries[index]
    }
    
    func getRecentDeliveries() async throws -> [Delivery] {
        let weekAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date())!
        return localDeliveries.filter { $0.receivedAt >= weekAgo }
    }
}
