//
//  DependencyContainer.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation

class DependencyContainer {
    let demoSessionStore: DemoSessionStore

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

    // Home ViewModels
    let homeSummaryViewModel: HomeSummaryViewModel
    let homeDeliveriesViewModel: HomeDeliveriesViewModel
    let homeUpcomingViewModel: HomeUpcomingViewModel
    let homeAnnouncementsViewModel: HomeAnnouncementsViewModel
    let homeCoordinatorViewModel: HomeCoordinatorViewModel

    init(
        demoSessionStore: DemoSessionStore = DemoSessionStore(),
        userRepository: UserRepositoryProtocol? = nil,
        apartmentRepository: ApartmentRepositoryProtocol? = nil,
        visitorRepository: VisitorRepositoryProtocol? = nil,
        deliveryRepository: DeliveryRepositoryProtocol? = nil,
        maintenanceRepository: MaintenanceRepositoryProtocol? = nil,
        paymentRepository: PaymentRepositoryProtocol? = nil,
        reservationRepository: ReservationRepositoryProtocol? = nil,
        announcementRepository: AnnouncementRepositoryProtocol? = nil,
        documentRepository: DocumentRepositoryProtocol? = nil,
        notificationRepository: NotificationRepositoryProtocol? = nil,
        communityRepository: CommunityRepositoryProtocol? = nil,
        authService: MockAuthService? = nil,
        notificationService: NotificationServiceProtocol = MockNotificationService(),
        homeUseCase: HomeUseCaseProtocol = HomeUseCase(),
        deliveriesUseCase: DeliveriesUseCaseProtocol = DeliveriesUseCase(),
        reservationsUseCase: ReservationsUseCaseProtocol = ReservationsUseCase(),
        maintenanceUseCase: MaintenanceUseCaseProtocol = MaintenanceUseCase(),
        paymentsUseCase: PaymentsUseCaseProtocol = PaymentsUseCase(),
        visitorsUseCase: VisitorsUseCaseProtocol = VisitorsUseCase()
    ) {
        let resolvedUserRepository = userRepository ?? MockUserRepository(demoSessionStore: demoSessionStore)
        let resolvedApartmentRepository = apartmentRepository ?? MockApartmentRepository(demoSessionStore: demoSessionStore)
        let resolvedVisitorRepository = visitorRepository ?? MockVisitorRepository(demoSessionStore: demoSessionStore)
        let resolvedDeliveryRepository = deliveryRepository ?? MockDeliveryRepository(demoSessionStore: demoSessionStore)
        let resolvedMaintenanceRepository = maintenanceRepository ?? MockMaintenanceRepository(demoSessionStore: demoSessionStore)
        let resolvedPaymentRepository = paymentRepository ?? MockPaymentRepository(demoSessionStore: demoSessionStore)
        let resolvedReservationRepository = reservationRepository ?? MockReservationRepository(demoSessionStore: demoSessionStore)
        let resolvedAnnouncementRepository = announcementRepository ?? MockAnnouncementRepository()
        let resolvedDocumentRepository = documentRepository ?? MockDocumentRepository()
        let resolvedNotificationRepository = notificationRepository ?? MockNotificationRepository()
        let resolvedCommunityRepository = communityRepository ?? MockCommunityRepository()
        let resolvedAuthService = authService ?? MockAuthService(
            userRepository: resolvedUserRepository,
            isAuthenticated: true,
            currentUser: demoSessionStore.currentUser
        )

        self.demoSessionStore = demoSessionStore
        self.userRepository = resolvedUserRepository
        self.apartmentRepository = resolvedApartmentRepository
        self.visitorRepository = resolvedVisitorRepository
        self.deliveryRepository = resolvedDeliveryRepository
        self.maintenanceRepository = resolvedMaintenanceRepository
        self.paymentRepository = resolvedPaymentRepository
        self.reservationRepository = resolvedReservationRepository
        self.announcementRepository = resolvedAnnouncementRepository
        self.documentRepository = resolvedDocumentRepository
        self.notificationRepository = resolvedNotificationRepository
        self.communityRepository = resolvedCommunityRepository
        self.authService = resolvedAuthService
        self.notificationService = notificationService
        self.homeUseCase = homeUseCase
        self.deliveriesUseCase = deliveriesUseCase
        self.reservationsUseCase = reservationsUseCase
        self.maintenanceUseCase = maintenanceUseCase
        self.paymentsUseCase = paymentsUseCase
        self.visitorsUseCase = visitorsUseCase
        // Create section ViewModels
        let summaryViewModel = HomeSummaryViewModel(
            paymentRepository: resolvedPaymentRepository,
            maintenanceRepository: resolvedMaintenanceRepository,
            homeUseCase: homeUseCase,
            authService: resolvedAuthService,
            apartmentRepository: resolvedApartmentRepository
        )

        let deliveriesViewModel = HomeDeliveriesViewModel(
            deliveryRepository: resolvedDeliveryRepository,
            homeUseCase: homeUseCase
        )

        let upcomingViewModel = HomeUpcomingViewModel(
            visitorRepository: resolvedVisitorRepository,
            reservationRepository: resolvedReservationRepository,
            maintenanceRepository: resolvedMaintenanceRepository,
            homeUseCase: homeUseCase
        )

        let announcementsViewModel = HomeAnnouncementsViewModel(
            announcementRepository: resolvedAnnouncementRepository,
            homeUseCase: homeUseCase
        )

        // Create coordinator ViewModel with section ViewModels
        let coordinatorViewModel = HomeCoordinatorViewModel(
            summaryViewModel: summaryViewModel,
            deliveriesViewModel: deliveriesViewModel,
            upcomingViewModel: upcomingViewModel,
            announcementsViewModel: announcementsViewModel,
            notificationRepository: resolvedNotificationRepository,
            homeUseCase: homeUseCase
        )

        // Assign to protocol-typed properties
        self.homeSummaryViewModel = summaryViewModel
        self.homeDeliveriesViewModel = deliveriesViewModel
        self.homeUpcomingViewModel = upcomingViewModel
        self.homeAnnouncementsViewModel = announcementsViewModel
        self.homeCoordinatorViewModel = coordinatorViewModel
    }

    func resetDemoSession() {
        demoSessionStore.reset()
        (userRepository as? MockUserRepository)?.restoreDemoUser(demoSessionStore.currentUser)
        authService.restoreDemoSession(user: demoSessionStore.currentUser)
    }

    static let shared = DependencyContainer()
}
