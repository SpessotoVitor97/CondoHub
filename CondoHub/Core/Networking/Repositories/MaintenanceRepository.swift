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
    private let demoSessionStore: DemoSessionStore?
    private var localRequests: [MaintenanceRequest] = []
    private var hasLoaded = false
    
    init(
        remoteDataSource: MaintenanceRemoteDataSourceProtocol = MaintenanceRemoteDataSource(),
        demoSessionStore: DemoSessionStore? = nil
    ) {
        self.remoteDataSource = remoteDataSource
        self.demoSessionStore = demoSessionStore
    }
    
    func getMaintenanceRequests() async throws -> [MaintenanceRequest] {
        if let demoSessionStore {
            return demoSessionStore.maintenanceRequests
        }
        if !hasLoaded {
            localRequests = try await remoteDataSource.fetchMaintenanceRequests()
            hasLoaded = true
        }
        return localRequests
    }
    
    func getMaintenanceRequest(id: UUID) async throws -> MaintenanceRequest {
        let requests = try await getMaintenanceRequests()
        guard let request = requests.first(where: { $0.id == id }) else {
            throw NSError(domain: "MaintenanceRepository", code: 404, userInfo: [NSLocalizedDescriptionKey: "Maintenance request not found"])
        }
        return request
    }
    
    func createMaintenanceRequest(_ request: MaintenanceRequest) async throws -> MaintenanceRequest {
        _ = try await getMaintenanceRequests()
        if let demoSessionStore {
            demoSessionStore.maintenanceRequests.insert(request, at: 0)
        } else {
            localRequests.insert(request, at: 0)
        }
        return request
    }
    
    func updateMaintenanceRequest(_ request: MaintenanceRequest) async throws -> MaintenanceRequest {
        let requests = try await getMaintenanceRequests()
        guard let index = requests.firstIndex(where: { $0.id == request.id }) else {
            throw NSError(domain: "MaintenanceRepository", code: 404, userInfo: [NSLocalizedDescriptionKey: "Maintenance request not found"])
        }
        if let demoSessionStore {
            demoSessionStore.maintenanceRequests[index] = request
        } else {
            localRequests[index] = request
        }
        return request
    }
    
    func cancelMaintenanceRequest(id: UUID) async throws {
        let requests = try await getMaintenanceRequests()
        guard let index = requests.firstIndex(where: { $0.id == id }) else {
            throw NSError(domain: "MaintenanceRepository", code: 404, userInfo: [NSLocalizedDescriptionKey: "Maintenance request not found"])
        }
        if let demoSessionStore {
            demoSessionStore.maintenanceRequests[index].status = .cancelled
        } else {
            localRequests[index].status = .cancelled
        }
    }
    
    func getActiveRequests() async throws -> [MaintenanceRequest] {
        let requests = try await getMaintenanceRequests()
        return requests.filter { $0.status != .completed && $0.status != .cancelled }
    }
}
