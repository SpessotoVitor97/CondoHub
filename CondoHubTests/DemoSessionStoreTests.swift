import Foundation
import Testing
@testable import CondoHub

@MainActor
struct DemoSessionStoreTests {
    @Test func seedIsCoherentAndResetRestoresTheBaseline() async throws {
        let referenceDate = Date(timeIntervalSince1970: 1_797_000_000)
        let store = DemoSessionStore(now: referenceDate)

        #expect(store.currentUser.apartmentId == store.apartment.id)
        #expect(store.apartment.number == "1204")
        #expect(store.visitors.count >= 1)
        #expect(store.deliveries.contains { $0.status == .readyForPickup })
        #expect(!store.maintenanceRequests.isEmpty)
        #expect(store.payments.contains { $0.status == .pending })
        #expect(!store.reservations.isEmpty)

        let originalVisitorNames = store.visitors.map(\.name)
        store.visitors.removeAll()
        store.reset(now: referenceDate)

        #expect(store.visitors.map(\.name) == originalVisitorNames)
    }

    @Test func homeLoadsItsSeededDataOnTheFirstRequest() async throws {
        let container = DependencyContainer(
            configuration: APIConfiguration(
                baseURL: URL(string: APIConfiguration.defaultBaseURLString)!,
                useMockData: true
            ),
            demoSessionStore: DemoSessionStore()
        )

        await container.homeCoordinatorViewModel.loadAllData()

        #expect(container.homeSummaryViewModel.userApartment?.number == "1204")
        #expect(!container.homeUpcomingViewModel.visitors.isEmpty)
        #expect(!container.homeUpcomingViewModel.reservations.isEmpty)
        #expect(!container.homeCoordinatorViewModel.deliveriesViewModel.recentDeliveries.isEmpty)
    }

    @Test func visitorCodeAndMutationSurviveRepositoryReads() async throws {
        let store = DemoSessionStore()
        let repository = MockVisitorRepository(demoSessionStore: store)
        let arrival = Calendar.current.date(byAdding: .day, value: 2, to: Date())!
        let visitor = Visitor(
            name: "Ana Demo",
            phone: "+55 11 90000-0000",
            arrivalDate: arrival,
            expirationDate: Calendar.current.date(byAdding: .hour, value: 2, to: arrival)!,
            accessCode: "",
            status: .pending,
            visitorType: .guest
        )

        let created = try await repository.createVisitor(visitor)
        let reloaded = try await repository.getVisitors()

        #expect(created.accessCode.count == 6)
        #expect(reloaded.contains { $0.id == created.id })
        #expect((try await repository.getUpcomingVisitors()).contains { $0.id == created.id })

        store.reset()
        #expect(try await repository.getVisitors().count == 2)
    }

    @Test func composedReservationFormStillOpensOnTheSeededConflict() async throws {
        let store = DemoSessionStore()
        let container = DependencyContainer(
            configuration: APIConfiguration(
                baseURL: URL(string: APIConfiguration.defaultBaseURLString)!,
                useMockData: true
            ),
            demoSessionStore: store
        )
        let seeded = try #require(store.reservations.first)
        let viewModel = container.makeReservationsViewModel()
        let form = viewModel.makeFormConfiguration()

        #expect(form == ReservationFormConfiguration(
            area: .partyRoom, date: seeded.date, startTime: "19:00", endTime: "23:00", isDemo: true
        ))
        #expect(viewModel.getAvailableTimeSlots(for: form.area, date: form.date).contains(form.startTime))
        #expect(viewModel.getEndTimeOptions(for: form.area, startTime: form.startTime).contains(form.endTime))
        #expect(await viewModel.checkAvailability(
            for: form.area, date: form.date, startTime: form.startTime, endTime: form.endTime
        ) == false)
    }

    @Test func reservationViewModelKeepsInjectedFormConfiguration() {
        let configuration = ReservationFormConfiguration(
            area: .pool, date: Date(timeIntervalSince1970: 1_800_000_000),
            startTime: "06:30", endTime: "07:30", isDemo: false
        )
        let viewModel = ReservationsViewModel(
            reservationRepository: MockReservationRepository(),
            reservationsUseCase: ReservationsUseCase(),
            formConfiguration: { configuration }
        )

        #expect(viewModel.makeFormConfiguration() == configuration)
    }

    @Test func reservationRulesRejectOverlapAndAllowOpenSlots() async throws {
        let store = DemoSessionStore()
        let repository = MockReservationRepository(demoSessionStore: store)
        let seeded = try #require(store.reservations.first)

        #expect(try await repository.checkAvailability(
            area: seeded.area,
            date: seeded.date,
            startTime: "20:00",
            endTime: "21:00"
        ) == false)
        #expect(try await repository.checkAvailability(
            area: seeded.area,
            date: seeded.date,
            startTime: "08:00",
            endTime: "09:00"
        ) == false)
        #expect(try await repository.checkAvailability(
            area: seeded.area,
            date: seeded.date,
            startTime: "15:00",
            endTime: "16:00"
        ))

        let booking = Reservation(
            area: seeded.area,
            date: seeded.date,
            startTime: "15:00",
            endTime: "16:00",
            status: .confirmed,
            reservationCode: "",
            fee: seeded.area.fee
        )
        let created = try await repository.createReservation(booking)

        #expect(!created.reservationCode.isEmpty)
        #expect(try await repository.checkAvailability(
            area: seeded.area,
            date: seeded.date,
            startTime: "15:30",
            endTime: "16:30"
        ) == false)
    }

    @Test func deliveryPaymentAndMaintenanceMutationsRemainInTheSession() async throws {
        let store = DemoSessionStore()
        let deliveryRepository = MockDeliveryRepository(demoSessionStore: store)
        let paymentRepository = MockPaymentRepository(demoSessionStore: store)
        let maintenanceRepository = MockMaintenanceRepository(demoSessionStore: store)

        let delivery = try #require(store.deliveries.first { $0.status == .readyForPickup })
        _ = try await deliveryRepository.markAsPickedUp(id: delivery.id)
        #expect(try await deliveryRepository.getDeliveries().first { $0.id == delivery.id }?.status == .pickedUp)

        let payment = try #require(store.payments.first { $0.status == .pending })
        _ = try await paymentRepository.processPayment(id: payment.id, method: .pix)
        #expect(try await paymentRepository.getPayments().first { $0.id == payment.id }?.status == .paid)

        let request = try #require(store.maintenanceRequests.first)
        try await maintenanceRepository.cancelMaintenanceRequest(id: request.id)
        #expect(try await maintenanceRepository.getMaintenanceRequests().first { $0.id == request.id }?.status == .cancelled)
    }
}
