//
//  DocumentRepository.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation

protocol DocumentRepositoryProtocol {
    func getDocuments() async throws -> [Document]
    func getDocument(id: UUID) async throws -> Document
    func getDocumentsByCategory(_ category: DocumentCategory) async throws -> [Document]
    func searchDocuments(query: String) async throws -> [Document]
}

class MockDocumentRepository: DocumentRepositoryProtocol {
    private var documents: [Document] = []
    
    init() {
        // Initialize with demo documents from MockDataFactory
        self.documents = MockDataFactory.createMockDocuments()
    }
    
    func getDocuments() async throws -> [Document] {
        return documents.sorted { $0.date > $1.date }
    }
    
    func getDocument(id: UUID) async throws -> Document {
        guard let document = documents.first(where: { $0.id == id }) else {
            throw NSError(domain: "DocumentRepository", code: 404, userInfo: [NSLocalizedDescriptionKey: "Document not found"])
        }
        return document
    }
    
    func getDocumentsByCategory(_ category: DocumentCategory) async throws -> [Document] {
        return documents.filter { $0.category == category }
    }
    
    func searchDocuments(query: String) async throws -> [Document] {
        let lowercasedQuery = query.lowercased()
        return documents.filter { document in
            document.title.lowercased().contains(lowercasedQuery) ||
            document.category.displayName.lowercased().contains(lowercasedQuery)
        }
    }
}
