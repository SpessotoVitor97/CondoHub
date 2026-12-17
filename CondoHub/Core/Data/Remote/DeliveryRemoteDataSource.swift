//
//  DeliveryRemoteDataSource.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation

/// Protocol for delivery remote data source
/// Single Responsibility: Only handles delivery data from remote
protocol DeliveryRemoteDataSourceProtocol {
    func fetchDeliveries() async throws -> [Delivery]
}

/// Concrete implementation for delivery remote data source
class DeliveryRemoteDataSource: DeliveryRemoteDataSourceProtocol {
    private let remoteDataSource: RemoteDataSourceProtocol
    
    init(remoteDataSource: RemoteDataSourceProtocol = RemoteDataSource()) {
        self.remoteDataSource = remoteDataSource
    }
    
    func fetchDeliveries() async throws -> [Delivery] {
        let dtos: [DeliveryDTO] = try await remoteDataSource.fetch(from: "deliveries")
        return try dtos.map { try $0.toModel() }
    }
}
