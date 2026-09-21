//
//  UserRemoteDataSource.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation

/// Protocol for user remote data source
/// Single Responsibility: Only handles user data from remote
protocol UserRemoteDataSourceProtocol {
    func fetchUsers() async throws -> [User]
}

/// Concrete implementation for user remote data source
class UserRemoteDataSource: UserRemoteDataSourceProtocol {
    private let remoteDataSource: RemoteDataSourceProtocol
    
    init(remoteDataSource: RemoteDataSourceProtocol = RemoteDataSource()) {
        self.remoteDataSource = remoteDataSource
    }
    
    func fetchUsers() async throws -> [User] {
        let dtos: [UserDTO] = try await remoteDataSource.fetch(from: "users")
        return dtos.map { $0.toModel() }
    }
}
