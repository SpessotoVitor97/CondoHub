//
//  CommunityRepository.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation

protocol CommunityRepositoryProtocol {
    func getPosts() async throws -> [CommunityPost]
    func getPost(id: UUID) async throws -> CommunityPost
    func createPost(_ post: CommunityPost) async throws -> CommunityPost
    func reportPost(id: UUID) async throws
    func getPostsByCategory(_ category: CommunityCategory) async throws -> [CommunityPost]
}

class MockCommunityRepository: CommunityRepositoryProtocol {
    private var posts: [CommunityPost] = []
    
    init() {
        // Initialize with demo community posts from MockDataFactory
        self.posts = MockDataFactory.createMockCommunityPosts()
    }
    
    func getPosts() async throws -> [CommunityPost] {
        return posts.sorted { $0.createdAt > $1.createdAt }
    }
    
    func getPost(id: UUID) async throws -> CommunityPost {
        guard let post = posts.first(where: { $0.id == id }) else {
            throw NSError(domain: "CommunityRepository", code: 404, userInfo: [NSLocalizedDescriptionKey: "Post not found"])
        }
        return post
    }
    
    func createPost(_ post: CommunityPost) async throws -> CommunityPost {
        posts.append(post)
        return post
    }
    
    func reportPost(id: UUID) async throws {
        guard let index = posts.firstIndex(where: { $0.id == id }) else {
            throw NSError(domain: "CommunityRepository", code: 404, userInfo: [NSLocalizedDescriptionKey: "Post not found"])
        }
        posts[index].isReported = true
    }
    
    func getPostsByCategory(_ category: CommunityCategory) async throws -> [CommunityPost] {
        return posts.filter { $0.category == category }
    }
}
