//
//  MaintenanceRemoteDataSource.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation

/// Protocol for maintenance remote data source
/// Single Responsibility: Only handles maintenance data from remote
protocol MaintenanceRemoteDataSourceProtocol {
    func fetchMaintenanceRequests() async throws -> [MaintenanceRequest]
}

/// Concrete implementation for maintenance remote data source
class MaintenanceRemoteDataSource: MaintenanceRemoteDataSourceProtocol {
    private let remoteDataSource: RemoteDataSourceProtocol
    
    init(remoteDataSource: RemoteDataSourceProtocol = RemoteDataSource()) {
        self.remoteDataSource = remoteDataSource
    }
    
    func fetchMaintenanceRequests() async throws -> [MaintenanceRequest] {
        let dtos: [MaintenanceRequestDTO] = try await remoteDataSource.fetch(from: "maintenance")
        return try dtos.map { try $0.toModel() }
    }
}
