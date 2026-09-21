//
//  MaintenanceRepository.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation

protocol MaintenanceRepositoryProtocol {
    func getMaintenanceRequests() async throws -> [MaintenanceRequest]
    func getMaintenanceRequest(id: UUID) async throws -> MaintenanceRequest
    func createMaintenanceRequest(_ request: MaintenanceRequest) async throws -> MaintenanceRequest
    func updateMaintenanceRequest(_ request: MaintenanceRequest) async throws -> MaintenanceRequest
    func cancelMaintenanceRequest(id: UUID) async throws
    func getActiveRequests() async throws -> [MaintenanceRequest]
}

class MockMaintenanceRepository: MaintenanceRepositoryProtocol {
    private let remoteDataSource: MaintenanceRemoteDataSourceProtocol
    private var localRequests: [MaintenanceRequest] = []
    
    init(remoteDataSource: MaintenanceRemoteDataSourceProtocol = MaintenanceRemoteDataSource()) {
        self.remoteDataSource = remoteDataSource
    }
    
    func getMaintenanceRequests() async throws -> [MaintenanceRequest] {
        let remoteRequests = try await remoteDataSource.fetchMaintenanceRequests()
        localRequests = remoteRequests
        return localRequests
    }
    
    func getMaintenanceRequest(id: UUID) async throws -> MaintenanceRequest {
        guard let request = localRequests.first(where: { $0.id == id }) else {
            throw NSError(domain: "MaintenanceRepository", code: 404, userInfo: [NSLocalizedDescriptionKey: "Maintenance request not found"])
        }
        return request
    }
    
    func createMaintenanceRequest(_ request: MaintenanceRequest) async throws -> MaintenanceRequest {
        localRequests.append(request)
        return request
    }
    
    func updateMaintenanceRequest(_ request: MaintenanceRequest) async throws -> MaintenanceRequest {
        guard let index = localRequests.firstIndex(where: { $0.id == request.id }) else {
            throw NSError(domain: "MaintenanceRepository", code: 404, userInfo: [NSLocalizedDescriptionKey: "Maintenance request not found"])
        }
        localRequests[index] = request
        return request
    }
    
    func cancelMaintenanceRequest(id: UUID) async throws {
        guard let index = localRequests.firstIndex(where: { $0.id == id }) else {
            throw NSError(domain: "MaintenanceRepository", code: 404, userInfo: [NSLocalizedDescriptionKey: "Maintenance request not found"])
        }
        localRequests[index].status = .cancelled
    }
    
    func getActiveRequests() async throws -> [MaintenanceRequest] {
        return localRequests.filter { $0.status != .completed && $0.status != .cancelled }
    }
}
