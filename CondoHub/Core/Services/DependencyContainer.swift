//
//  DependencyContainer.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation

class DependencyContainer {
    let configuration: APIConfiguration
    let demoSessionStore: DemoSessionStore
    let tokenStore: TokenStoreProtocol
    let staffApartmentContext = StaffApartmentContext()

    var isUsingMockData: Bool {
        configuration.useMockData
    }

    func makeReservationsViewModel() -> ReservationsViewModel {
        ReservationsViewModel(
            reservationRepository: reservationRepository,
            reservationsUseCase: reservationsUseCase,
            formConfiguration: { [demoSessionStore, isUsingMockData] in
                ReservationFormConfiguration(
                    area: .partyRoom,
                    date: (isUsingMockData ? demoSessionStore.reservations.first?.date : nil) ?? Date(),
                    startTime: "19:00",
                    endTime: "23:00",
                    isDemo: isUsingMockData
                )
            }
        )
    }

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
    let authService: AuthService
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
        configuration: APIConfiguration = .current,
        tokenStore: TokenStoreProtocol? = nil,
        urlSession: URLSession = .shared,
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
        authService: AuthService? = nil,
        notificationService: NotificationServiceProtocol = MockNotificationService(),
        homeUseCase: HomeUseCaseProtocol = HomeUseCase(),
        deliveriesUseCase: DeliveriesUseCaseProtocol = DeliveriesUseCase(),
        reservationsUseCase: ReservationsUseCaseProtocol = ReservationsUseCase(),
        maintenanceUseCase: MaintenanceUseCaseProtocol = MaintenanceUseCase(),
        paymentsUseCase: PaymentsUseCaseProtocol = PaymentsUseCase(),
        visitorsUseCase: VisitorsUseCaseProtocol = VisitorsUseCase()
    ) {
        self.configuration = configuration
        self.demoSessionStore = demoSessionStore

        let resolvedTokenStore: TokenStoreProtocol = tokenStore
            ?? (configuration.useMockData ? InMemoryTokenStore() : KeychainTokenStore())
        if ProcessInfo.processInfo.arguments.contains("--reset-auth-session") {
            resolvedTokenStore.clearSession()
            resolvedTokenStore.clearPIN()
        }
        self.tokenStore = resolvedTokenStore

        let resolvedUserRepository: UserRepositoryProtocol
        let resolvedApartmentRepository: ApartmentRepositoryProtocol
        let resolvedVisitorRepository: VisitorRepositoryProtocol
        let resolvedDeliveryRepository: DeliveryRepositoryProtocol
        let resolvedMaintenanceRepository: MaintenanceRepositoryProtocol
        let resolvedPaymentRepository: PaymentRepositoryProtocol
        let resolvedReservationRepository: ReservationRepositoryProtocol
        let resolvedAnnouncementRepository: AnnouncementRepositoryProtocol
        let resolvedDocumentRepository: DocumentRepositoryProtocol
        let resolvedNotificationRepository: NotificationRepositoryProtocol
        let resolvedCommunityRepository: CommunityRepositoryProtocol
        let resolvedAuthService: AuthService

        if configuration.useMockData {
            resolvedUserRepository = userRepository ?? MockUserRepository(demoSessionStore: demoSessionStore)
            resolvedApartmentRepository = apartmentRepository ?? MockApartmentRepository(demoSessionStore: demoSessionStore)
            resolvedVisitorRepository = visitorRepository ?? MockVisitorRepository(demoSessionStore: demoSessionStore)
            resolvedDeliveryRepository = deliveryRepository ?? MockDeliveryRepository(demoSessionStore: demoSessionStore)
            resolvedMaintenanceRepository = maintenanceRepository ?? MockMaintenanceRepository(demoSessionStore: demoSessionStore)
            resolvedPaymentRepository = paymentRepository ?? MockPaymentRepository(demoSessionStore: demoSessionStore)
            resolvedReservationRepository = reservationRepository ?? MockReservationRepository(demoSessionStore: demoSessionStore)
            resolvedAnnouncementRepository = announcementRepository ?? MockAnnouncementRepository()
            resolvedDocumentRepository = documentRepository ?? MockDocumentRepository()
            resolvedNotificationRepository = notificationRepository ?? MockNotificationRepository()
            resolvedCommunityRepository = communityRepository ?? MockCommunityRepository()
            resolvedAuthService = authService ?? MockAuthService(
                userRepository: resolvedUserRepository,
                isAuthenticated: true,
                currentUser: demoSessionStore.currentUser
            )
        } else {
            let apiClient = URLSessionAPIClient(
                configuration: configuration,
                session: urlSession,
                tokenProvider: { resolvedTokenStore.loadSession()?.accessToken }
            )

            resolvedUserRepository = userRepository ?? APIUserRepository(
                apiClient: apiClient,
                tokenStore: resolvedTokenStore
            )
            resolvedApartmentRepository = apartmentRepository ?? APIApartmentRepository(
                apiClient: apiClient,
                tokenStore: resolvedTokenStore
            )
            let apartmentContext = self.staffApartmentContext
            let staffApartmentIdProvider: () -> UUID? = {
                apartmentContext.selectedApartmentId ?? resolvedTokenStore.loadSession()?.user.apartmentId
            }
            let roleProvider: () -> UserRole? = {
                resolvedTokenStore.loadSession()?.user.role
            }

            resolvedVisitorRepository = visitorRepository ?? APIVisitorRepository(
                apiClient: apiClient,
                apartmentIdProvider: staffApartmentIdProvider,
                roleProvider: roleProvider
            )
            resolvedDeliveryRepository = deliveryRepository ?? APIDeliveryRepository(
                apiClient: apiClient,
                apartmentIdProvider: staffApartmentIdProvider,
                recipientNameProvider: { resolvedTokenStore.loadSession()?.user.name },
                roleProvider: roleProvider
            )
            resolvedMaintenanceRepository = maintenanceRepository ?? APIMaintenanceRepository(
                apiClient: apiClient,
                apartmentIdProvider: staffApartmentIdProvider,
                roleProvider: roleProvider
            )
            resolvedPaymentRepository = paymentRepository ?? APIPaymentRepository(
                apiClient: apiClient,
                apartmentIdProvider: staffApartmentIdProvider,
                roleProvider: roleProvider
            )
            resolvedReservationRepository = reservationRepository ?? APIReservationRepository(
                apiClient: apiClient,
                apartmentIdProvider: staffApartmentIdProvider,
                roleProvider: roleProvider
            )
            resolvedAnnouncementRepository = announcementRepository ?? APIAnnouncementRepository(apiClient: apiClient)
            resolvedDocumentRepository = documentRepository ?? APIDocumentRepository(apiClient: apiClient)
            resolvedNotificationRepository = notificationRepository ?? APINotificationRepository(apiClient: apiClient)
            resolvedCommunityRepository = communityRepository ?? APICommunityRepository(
                apiClient: apiClient,
                apartmentIdProvider: staffApartmentIdProvider,
                roleProvider: roleProvider
            )
            resolvedAuthService = authService ?? AuthService(
                userRepository: resolvedUserRepository,
                tokenStore: resolvedTokenStore
            )

            apiClient.onUnauthorized = { [weak resolvedAuthService] in
                Task { @MainActor in
                    resolvedAuthService?.handleUnauthorized()
                }
            }
        }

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

        let apartmentContext = self.staffApartmentContext
        resolvedAuthService.onSessionCleared = { [weak coordinatorViewModel] in
            apartmentContext.clear()
            coordinatorViewModel?.clearData()
        }
    }

    @MainActor
    func resetDemoSession() {
        demoSessionStore.reset()
        (userRepository as? MockUserRepository)?.restoreDemoUser(demoSessionStore.currentUser)
        authService.restoreDemoSession(user: demoSessionStore.currentUser)
    }

    static let shared = DependencyContainer()
}
