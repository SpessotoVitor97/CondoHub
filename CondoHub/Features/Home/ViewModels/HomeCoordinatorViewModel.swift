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
    @Published var unreadNotificationCount: Int = 0
    @Published var selectedAnnouncement: Announcement?
    @Published var error: AppError?
    
    // MARK: - Sheet States
    @Published var showVisitorSheet = false
    @Published var showReservationSheet = false
    @Published var showMaintenanceSheet = false
    @Published var showDeliverySheet = false
    @Published var showPaymentSheet = false
    @Published var showConciergeSheet = false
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
        isLoading = true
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
        
        isLoading = false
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
        upcomingViewModel.showVisitorRegistration()
        showVisitorSheet = true
    }
    
    func showReservationCreation() {
        upcomingViewModel.showReservationCreation()
        showReservationSheet = true
    }
    
    func showMaintenanceRequest() {
        upcomingViewModel.showMaintenanceRequest()
        showMaintenanceSheet = true
    }
    
    func showDeliveryManagement() {
        deliveriesViewModel.showDeliveryManagement()
        showDeliverySheet = true
    }
    
    func showPaymentManagement() {
        showPaymentSheet = true
    }
    
    func showConcierge() {
        showConciergeSheet = true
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
}