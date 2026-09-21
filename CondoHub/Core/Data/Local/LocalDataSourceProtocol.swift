//
//  LocalDataSourceProtocol.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation
import SwiftData

/// Base protocol for local data sources
/// Follows Dependency Inversion Principle
protocol LocalDataSourceProtocol {
    func fetch<T: PersistentModel>(_ type: T.Type) async throws -> [T]
    func save<T: PersistentModel>(_ item: T) async throws
    func delete<T: PersistentModel>(_ item: T) async throws
    func clear<T: PersistentModel>(_ type: T.Type) async throws
}

/// Concrete implementation for local data source using SwiftData
class LocalDataSource: LocalDataSourceProtocol {
    private let modelContext: ModelContext
    
    init(modelContext: ModelContext) {
        self.modelContext = modelContext
    }
    
    func fetch<T: PersistentModel>(_ type: T.Type) async throws -> [T] {
        let descriptor = FetchDescriptor<T>()
        return try modelContext.fetch(descriptor)
    }
    
    func save<T: PersistentModel>(_ item: T) async throws {
        modelContext.insert(item)
        try modelContext.save()
    }
    
    func delete<T: PersistentModel>(_ item: T) async throws {
        modelContext.delete(item)
        try modelContext.save()
    }
    
    func clear<T: PersistentModel>(_ type: T.Type) async throws {
        try modelContext.delete(model: T.self)
        try modelContext.save()
    }
}
