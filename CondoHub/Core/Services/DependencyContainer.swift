//
//  DependencyContainer.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation

class DependencyContainer {
    // Repositories
    let userRepository: UserRepositoryProtocol
    let apartmentRepository: ApartmentRepositoryProtocol
    let visitorRepository: VisitorRepositoryProtocol
    let deliveryRepository: DeliveryRepositoryProtocol
    let maintenanceRepository: MaintenanceRepositoryProtocol
    let paymentRepository: PaymentRepositoryProtocol
    let reservationRepository: ReservationRepositoryProtocol
    let announcementRepository: AnnouncementRepositoryProtocol
    let documentRepository: DocumentRepositoryProtocol
    let notificationRepository: NotificationRepositoryProtocol
    let communityRepository: CommunityRepositoryProtocol
    
    // Services
    let authService: MockAuthService
    let notificationService: NotificationServiceProtocol
    
    // Use Cases
    let homeUseCase: HomeUseCaseProtocol
    let deliveriesUseCase: DeliveriesUseCaseProtocol
    let reservationsUseCase: ReservationsUseCaseProtocol
    let maintenanceUseCase: MaintenanceUseCaseProtocol
    let paymentsUseCase: PaymentsUseCaseProtocol
    let visitorsUseCase: VisitorsUseCaseProtocol
    
    // Navigation
    let appCoordinator: AppCoordinator
    
    // Home ViewModels
    let homeSummaryViewModel: HomeSummaryViewModel
    let homeDeliveriesViewModel: HomeDeliveriesViewModel
    let homeUpcomingViewModel: HomeUpcomingViewModel
    let homeAnnouncementsViewModel: HomeAnnouncementsViewModel
    let homeCoordinatorViewModel: HomeCoordinatorViewModel
    
    init(
        userRepository: UserRepositoryProtocol = MockUserRepository(),
        apartmentRepository: ApartmentRepositoryProtocol = MockApartmentRepository(),
        visitorRepository: VisitorRepositoryProtocol = MockVisitorRepository(),
        deliveryRepository: DeliveryRepositoryProtocol = MockDeliveryRepository(),
        maintenanceRepository: MaintenanceRepositoryProtocol = MockMaintenanceRepository(),
        paymentRepository: PaymentRepositoryProtocol = MockPaymentRepository(),
        reservationRepository: ReservationRepositoryProtocol = MockReservationRepository(),
        announcementRepository: AnnouncementRepositoryProtocol = MockAnnouncementRepository(),
        documentRepository: DocumentRepositoryProtocol = MockDocumentRepository(),
        notificationRepository: NotificationRepositoryProtocol = MockNotificationRepository(),
        communityRepository: CommunityRepositoryProtocol = MockCommunityRepository(),
        authService: MockAuthService = MockAuthService(isAuthenticated: true),
        notificationService: NotificationServiceProtocol = MockNotificationService(),
        homeUseCase: HomeUseCaseProtocol = HomeUseCase(),
        deliveriesUseCase: DeliveriesUseCaseProtocol = DeliveriesUseCase(),
        reservationsUseCase: ReservationsUseCaseProtocol = ReservationsUseCase(),
        maintenanceUseCase: MaintenanceUseCaseProtocol = MaintenanceUseCase(),
        paymentsUseCase: PaymentsUseCaseProtocol = PaymentsUseCase(),
        visitorsUseCase: VisitorsUseCaseProtocol = VisitorsUseCase()
    ) {
        self.userRepository = userRepository
        self.apartmentRepository = apartmentRepository
        self.visitorRepository = visitorRepository
        self.deliveryRepository = deliveryRepository
        self.maintenanceRepository = maintenanceRepository
        self.paymentRepository = paymentRepository
        self.reservationRepository = reservationRepository
        self.announcementRepository = announcementRepository
        self.documentRepository = documentRepository
        self.notificationRepository = notificationRepository
        self.communityRepository = communityRepository
        self.authService = authService
        self.notificationService = notificationService
        self.homeUseCase = homeUseCase
        self.deliveriesUseCase = deliveriesUseCase
        self.reservationsUseCase = reservationsUseCase
        self.maintenanceUseCase = maintenanceUseCase
        self.paymentsUseCase = paymentsUseCase
        self.visitorsUseCase = visitorsUseCase
        self.appCoordinator = AppCoordinator()
        
        // Create section ViewModels
        let summaryViewModel = HomeSummaryViewModel(
            paymentRepository: paymentRepository,
            maintenanceRepository: maintenanceRepository,
            homeUseCase: homeUseCase,
            authService: authService
        )
        
        let deliveriesViewModel = HomeDeliveriesViewModel(
            deliveryRepository: deliveryRepository,
            homeUseCase: homeUseCase
        )
        
        let upcomingViewModel = HomeUpcomingViewModel(
            visitorRepository: visitorRepository,
            reservationRepository: reservationRepository,
            maintenanceRepository: maintenanceRepository,
            homeUseCase: homeUseCase
        )
        
        let announcementsViewModel = HomeAnnouncementsViewModel(
            announcementRepository: announcementRepository,
            homeUseCase: homeUseCase
        )
        
        // Create coordinator ViewModel with section ViewModels
        let coordinatorViewModel = HomeCoordinatorViewModel(
            summaryViewModel: summaryViewModel,
            deliveriesViewModel: deliveriesViewModel,
            upcomingViewModel: upcomingViewModel,
            announcementsViewModel: announcementsViewModel,
            notificationRepository: notificationRepository,
            homeUseCase: homeUseCase
        )
        
        // Assign to protocol-typed properties
        self.homeSummaryViewModel = summaryViewModel
        self.homeDeliveriesViewModel = deliveriesViewModel
        self.homeUpcomingViewModel = upcomingViewModel
        self.homeAnnouncementsViewModel = announcementsViewModel
        self.homeCoordinatorViewModel = coordinatorViewModel
    }
    
    static let shared = DependencyContainer()
}
