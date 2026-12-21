//
//  PaymentRemoteDataSource.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation

/// Protocol for payment remote data source
/// Single Responsibility: Only handles payment data from remote
protocol PaymentRemoteDataSourceProtocol {
    func fetchPayments() async throws -> [Payment]
}

/// Concrete implementation for payment remote data source
class PaymentRemoteDataSource: PaymentRemoteDataSourceProtocol {
    private let remoteDataSource: RemoteDataSourceProtocol
    
    init(remoteDataSource: RemoteDataSourceProtocol = RemoteDataSource()) {
        self.remoteDataSource = remoteDataSource
    }
    
    func fetchPayments() async throws -> [Payment] {
        let dtos: [PaymentDTO] = try await remoteDataSource.fetch(from: "payments")
        return try dtos.map { try $0.toModel() }
    }
}
