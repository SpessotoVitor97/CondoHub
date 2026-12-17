//
//  ReservationRemoteDataSource.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation

/// Protocol for reservation remote data source
/// Single Responsibility: Only handles reservation data from remote
protocol ReservationRemoteDataSourceProtocol {
    func fetchReservations() async throws -> [Reservation]
}

/// Concrete implementation for reservation remote data source
class ReservationRemoteDataSource: ReservationRemoteDataSourceProtocol {
    private let remoteDataSource: RemoteDataSourceProtocol
    
    init(remoteDataSource: RemoteDataSourceProtocol = RemoteDataSource()) {
        self.remoteDataSource = remoteDataSource
    }
    
    func fetchReservations() async throws -> [Reservation] {
        let dtos: [ReservationDTO] = try await remoteDataSource.fetch(from: "reservations")
        return try dtos.map { try $0.toModel() }
    }
}
