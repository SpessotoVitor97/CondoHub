//
//  VisitorRemoteDataSource.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation

/// Protocol for visitor remote data source
/// Single Responsibility: Only handles visitor data from remote
protocol VisitorRemoteDataSourceProtocol {
    func fetchVisitors() async throws -> [Visitor]
}

/// Concrete implementation for visitor remote data source
class VisitorRemoteDataSource: VisitorRemoteDataSourceProtocol {
    private let remoteDataSource: RemoteDataSourceProtocol
    
    init(remoteDataSource: RemoteDataSourceProtocol = RemoteDataSource()) {
        self.remoteDataSource = remoteDataSource
    }
    
    func fetchVisitors() async throws -> [Visitor] {
        let dtos: [VisitorDTO] = try await remoteDataSource.fetch(from: "visitors")
        return try dtos.map { try $0.toModel() }
    }
}
