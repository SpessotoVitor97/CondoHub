//
//  HomeCoordinatorViewModel.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation
import SwiftUI
import Combine

/// Coordinator ViewModel that manages sheet states and coordinates section ViewModels
/// Follows Single Responsibility Principle: only handles coordination and UI state management
@MainActor
class HomeCoordinatorViewModel: HomeCoordinatorViewModelProtocol {
    // MARK: - Published Properties
    @Published var isLoading = false
    @Published private(set) var hasLoaded = false
    @Published var unreadNotificationCount: Int = 0
    @Published var selectedAnnouncement: Announcement?
    @Published var error: AppError?
    
    // MARK: - Sheet States
    @Published var showVisitorSheet = false
    @Published var showReservationSheet = false
    @Published var showMaintenanceSheet = false
    @Published var showDeliverySheet = false
    @Published var showNotificationSheet = false
    
    // MARK: - Section ViewModels
    let summaryViewModel: HomeSummaryViewModel
    let deliveriesViewModel: HomeDeliveriesViewModel
    let upcomingViewModel: HomeUpcomingViewModel
    let announcementsViewModel: HomeAnnouncementsViewModel
    
    // MARK: - Dependencies
    private let notificationRepository: NotificationRepositoryProtocol
    private let homeUseCase: HomeUseCaseProtocol
    
    // MARK: - Initialization
    init(
        summaryViewModel: HomeSummaryViewModel,
        deliveriesViewModel: HomeDeliveriesViewModel,
        upcomingViewModel: HomeUpcomingViewModel,
        announcementsViewModel: HomeAnnouncementsViewModel,
        notificationRepository: NotificationRepositoryProtocol,
        homeUseCase: HomeUseCaseProtocol
    ) {
        self.summaryViewModel = summaryViewModel
        self.deliveriesViewModel = deliveriesViewModel
        self.upcomingViewModel = upcomingViewModel
        self.announcementsViewModel = announcementsViewModel
        self.notificationRepository = notificationRepository
        self.homeUseCase = homeUseCase
    }
    
    // MARK: - Public Methods
    func loadAllData() async {
        guard !isLoading else { return }
        isLoading = true
        defer {
            isLoading = false
            hasLoaded = true
        }
        error = nil
        
        // Load all section data in parallel
        async let summaryTask = summaryViewModel.loadSummaryData()
        async let deliveriesTask = deliveriesViewModel.loadDeliveries()
        async let upcomingTask = upcomingViewModel.loadUpcomingData()
        async let announcementsTask = announcementsViewModel.loadAnnouncements()
        async let notificationsTask = loadNotifications()
        
        await summaryTask
        await deliveriesTask
        await upcomingTask
        await announcementsTask
        await notificationsTask
        
        error = summaryViewModel.error
            ?? deliveriesViewModel.error
            ?? upcomingViewModel.error
            ?? announcementsViewModel.error
            ?? error
    }
    
    private func loadNotifications() async {
        do {
            let notifications = try await notificationRepository.getNotifications()
            unreadNotificationCount = homeUseCase.getUnreadNotificationCount(from: notifications)
        } catch {
            self.error = .dataError("Não foi possível carregar as notificações")
        }
    }
    
    // MARK: - Action Methods (delegated to section ViewModels)
    func showVisitorRegistration() {
        showVisitorSheet = true
    }
    
    func showReservationCreation() {
        showReservationSheet = true
    }
    
    func showMaintenanceRequest() {
        showMaintenanceSheet = true
    }
    
    func showDeliveryManagement() {
        showDeliverySheet = true
    }
    
    func showNotifications() {
        showNotificationSheet = true
    }
    
    func selectAnnouncement(_ announcement: Announcement) {
        selectedAnnouncement = announcement
    }
    
    func clearError() {
        error = nil
    }

    func clearData() {
        hasLoaded = false
        unreadNotificationCount = 0
        selectedAnnouncement = nil
        error = nil
        showVisitorSheet = false
        showReservationSheet = false
        showMaintenanceSheet = false
        showDeliverySheet = false
        showNotificationSheet = false
        summaryViewModel.clearData()
        deliveriesViewModel.clearData()
        upcomingViewModel.clearData()
        announcementsViewModel.clearData()
    }
}