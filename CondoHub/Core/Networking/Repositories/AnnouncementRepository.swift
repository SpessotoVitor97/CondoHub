//
//  AnnouncementRepository.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation

protocol AnnouncementRepositoryProtocol {
    func getAnnouncements() async throws -> [Announcement]
    func getAnnouncement(id: UUID) async throws -> Announcement
    func markAsRead(id: UUID) async throws
    func getUnreadAnnouncements() async throws -> [Announcement]
}

class MockAnnouncementRepository: AnnouncementRepositoryProtocol {
    private var announcements: [Announcement] = []
    
    init() {
        // Initialize with demo announcements from MockDataFactory
        self.announcements = MockDataFactory.createMockAnnouncements()
    }
    
    func getAnnouncements() async throws -> [Announcement] {
        return announcements.sorted { $0.createdAt > $1.createdAt }
    }
    
    func getAnnouncement(id: UUID) async throws -> Announcement {
        guard let announcement = announcements.first(where: { $0.id == id }) else {
            throw NSError(domain: "AnnouncementRepository", code: 404, userInfo: [NSLocalizedDescriptionKey: "Announcement not found"])
        }
        return announcement
    }
    
    func markAsRead(id: UUID) async throws {
        guard let index = announcements.firstIndex(where: { $0.id == id }) else {
            throw NSError(domain: "AnnouncementRepository", code: 404, userInfo: [NSLocalizedDescriptionKey: "Announcement not found"])
        }
        announcements[index].isRead = true
    }
    
    func getUnreadAnnouncements() async throws -> [Announcement] {
        return announcements.filter { !$0.isRead }
    }
}
