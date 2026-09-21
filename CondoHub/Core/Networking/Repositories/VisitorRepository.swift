//
//  VisitorRepository.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation

protocol VisitorRepositoryProtocol {
    func getVisitors() async throws -> [Visitor]
    func getVisitor(id: UUID) async throws -> Visitor
    func createVisitor(_ visitor: Visitor) async throws -> Visitor
    func updateVisitor(_ visitor: Visitor) async throws -> Visitor
    func cancelVisitor(id: UUID) async throws
    func getUpcomingVisitors() async throws -> [Visitor]
    func getVisitorHistory() async throws -> [Visitor]
}

class MockVisitorRepository: VisitorRepositoryProtocol {
    private let remoteDataSource: VisitorRemoteDataSourceProtocol
    private var localVisitors: [Visitor] = []
    
    init(remoteDataSource: VisitorRemoteDataSourceProtocol = VisitorRemoteDataSource()) {
        self.remoteDataSource = remoteDataSource
    }
    
    func getVisitors() async throws -> [Visitor] {
        let remoteVisitors = try await remoteDataSource.fetchVisitors()
        localVisitors = remoteVisitors
        return localVisitors
    }
    
    func getVisitor(id: UUID) async throws -> Visitor {
        guard let visitor = localVisitors.first(where: { $0.id == id }) else {
            throw NSError(domain: "VisitorRepository", code: 404, userInfo: [NSLocalizedDescriptionKey: "Visitor not found"])
        }
        return visitor
    }
    
    func createVisitor(_ visitor: Visitor) async throws -> Visitor {
        let newVisitor = visitor
        localVisitors.append(newVisitor)
        return newVisitor
    }
    
    func updateVisitor(_ visitor: Visitor) async throws -> Visitor {
        guard let index = localVisitors.firstIndex(where: { $0.id == visitor.id }) else {
            throw NSError(domain: "VisitorRepository", code: 404, userInfo: [NSLocalizedDescriptionKey: "Visitor not found"])
        }
        localVisitors[index] = visitor
        return visitor
    }
    
    func cancelVisitor(id: UUID) async throws {
        guard let index = localVisitors.firstIndex(where: { $0.id == id }) else {
            throw NSError(domain: "VisitorRepository", code: 404, userInfo: [NSLocalizedDescriptionKey: "Visitor not found"])
        }
        localVisitors[index].status = .cancelled
    }
    
    func getUpcomingVisitors() async throws -> [Visitor] {
        let now = Date()
        return localVisitors.filter { $0.arrivalDate >= now && $0.status != .cancelled }
    }
    
    func getVisitorHistory() async throws -> [Visitor] {
        let now = Date()
        return localVisitors.filter { $0.arrivalDate < now || $0.status == .cancelled }
    }
    
    private func generateAccessCode() -> String {
        let letters = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
        return String((0..<6).map { _ in letters.randomElement()! })
    }
}
