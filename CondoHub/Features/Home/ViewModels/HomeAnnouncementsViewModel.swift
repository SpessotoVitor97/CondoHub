//
//  HomeAnnouncementsViewModel.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation
import SwiftUI
import Combine

/// ViewModel for home announcements section
/// Follows Single Responsibility Principle: only handles announcement-related state and logic
@MainActor
class HomeAnnouncementsViewModel: HomeAnnouncementsViewModelProtocol {
    // MARK: - Published Properties
    @Published var announcements: [Announcement] = []
    @Published var importantAnnouncement: Announcement?
    @Published var recentAnnouncements: [Announcement] = []
    @Published var selectedAnnouncement: Announcement?
    @Published var error: AppError?
    
    // MARK: - Dependencies
    private let announcementRepository: AnnouncementRepositoryProtocol
    private let homeUseCase: HomeUseCaseProtocol
    
    // MARK: - Initialization
    init(
        announcementRepository: AnnouncementRepositoryProtocol,
        homeUseCase: HomeUseCaseProtocol
    ) {
        self.announcementRepository = announcementRepository
        self.homeUseCase = homeUseCase
    }
    
    // MARK: - Public Methods
    func loadAnnouncements() async {
        do {
            announcements = try await announcementRepository.getAnnouncements()
            importantAnnouncement = homeUseCase.getImportantAnnouncement(from: announcements)
            recentAnnouncements = homeUseCase.getRecentAnnouncements(from: announcements)
            error = nil
        } catch {
            self.error = .dataError("Não foi possível carregar os anúncios")
        }
    }
    
    func selectAnnouncement(_ announcement: Announcement) {
        selectedAnnouncement = announcement
    }

    func clearData() {
        announcements = []
        importantAnnouncement = nil
        recentAnnouncements = []
        selectedAnnouncement = nil
        error = nil
    }
}