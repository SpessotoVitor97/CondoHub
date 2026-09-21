//
//  RemoteDataSourceProtocol.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation

/// Base protocol for remote data sources
/// Follows Dependency Inversion Principle
protocol RemoteDataSourceProtocol {
    func fetch<T: Decodable>(from endpoint: String) async throws -> T
}

/// Concrete implementation for remote data source
/// Currently reads from JSON files, ready for real API integration
class RemoteDataSource: RemoteDataSourceProtocol {
    private let fileManager: FileManager
    private let bundle: Bundle
    
    init(fileManager: FileManager = .default, bundle: Bundle = .main) {
        self.fileManager = fileManager
        self.bundle = bundle
    }
    
    func fetch<T: Decodable>(from endpoint: String) async throws -> T {
        // For now, read from JSON files
        // Later, this can be replaced with real API calls
        guard let path = bundle.path(forResource: endpoint, ofType: "json") else {
            throw RemoteDataSourceError.fileNotFound(endpoint)
        }
        
        let data = try Data(contentsOf: URL(fileURLWithPath: path))
        return try JSONDecoder().decode(T.self, from: data)
    }
}

enum RemoteDataSourceError: Error, LocalizedError {
    case fileNotFound(String)
    case decodingError(Error)
    case networkError(Error)
    
    var errorDescription: String? {
        switch self {
        case .fileNotFound(let file):
            return "Mock data file not found: \(file).json"
        case .decodingError(let error):
            return "Failed to decode data: \(error.localizedDescription)"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        }
    }
}
