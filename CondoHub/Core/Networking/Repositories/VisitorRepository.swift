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
    private let demoSessionStore: DemoSessionStore?
    private var localVisitors: [Visitor] = []
    private var hasLoaded = false
    
    init(
        remoteDataSource: VisitorRemoteDataSourceProtocol = VisitorRemoteDataSource(),
        demoSessionStore: DemoSessionStore? = nil
    ) {
        self.remoteDataSource = remoteDataSource
        self.demoSessionStore = demoSessionStore
    }
    
    func getVisitors() async throws -> [Visitor] {
        if let demoSessionStore {
            return demoSessionStore.visitors
        }
        if !hasLoaded {
            localVisitors = try await remoteDataSource.fetchVisitors()
            hasLoaded = true
        }
        return localVisitors
    }
    
    func getVisitor(id: UUID) async throws -> Visitor {
        let visitors = try await getVisitors()
        guard let visitor = visitors.first(where: { $0.id == id }) else {
            throw NSError(domain: "VisitorRepository", code: 404, userInfo: [NSLocalizedDescriptionKey: "Visitor not found"])
        }
        return visitor
    }
    
    func createVisitor(_ visitor: Visitor) async throws -> Visitor {
        let newVisitor = visitor
        if newVisitor.accessCode.isEmpty {
            newVisitor.accessCode = generateAccessCode()
        }
        _ = try await getVisitors()
        if let demoSessionStore {
            demoSessionStore.visitors.insert(newVisitor, at: 0)
        } else {
            localVisitors.insert(newVisitor, at: 0)
        }
        return newVisitor
    }
    
    func updateVisitor(_ visitor: Visitor) async throws -> Visitor {
        let visitors = try await getVisitors()
        guard let index = visitors.firstIndex(where: { $0.id == visitor.id }) else {
            throw NSError(domain: "VisitorRepository", code: 404, userInfo: [NSLocalizedDescriptionKey: "Visitor not found"])
        }
        if let demoSessionStore {
            demoSessionStore.visitors[index] = visitor
        } else {
            localVisitors[index] = visitor
        }
        return visitor
    }
    
    func cancelVisitor(id: UUID) async throws {
        let visitors = try await getVisitors()
        guard let index = visitors.firstIndex(where: { $0.id == id }) else {
            throw NSError(domain: "VisitorRepository", code: 404, userInfo: [NSLocalizedDescriptionKey: "Visitor not found"])
        }
        if let demoSessionStore {
            demoSessionStore.visitors[index].status = .cancelled
        } else {
            localVisitors[index].status = .cancelled
        }
    }
    
    func getUpcomingVisitors() async throws -> [Visitor] {
        let now = Date()
        let visitors = try await getVisitors()
        return visitors.filter { $0.arrivalDate >= now && $0.status != .cancelled }
    }
    
    func getVisitorHistory() async throws -> [Visitor] {
        let now = Date()
        let visitors = try await getVisitors()
        return visitors.filter { $0.arrivalDate < now || $0.status == .cancelled }
    }
    
    private func generateAccessCode() -> String {
        let letters = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
        return String((0..<6).map { _ in letters.randomElement()! })
    }
}
