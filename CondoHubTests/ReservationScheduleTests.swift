import Foundation
import Testing
@testable import CondoHub

@MainActor
struct ReservationScheduleTests {
    private let now: Date
    private let today: Date

    init() throws {
        let calendar = Calendar.current
        now = try #require(calendar.date(from: DateComponents(year: 2027, month: 6, day: 15, hour: 15)))
        today = calendar.startOfDay(for: now)
    }

    private func makeRepository(reservations: [Reservation] = []) -> MockReservationRepository {
        let now = now
        let store = DemoSessionStore(now: now)
        store.reservations = reservations
        return MockReservationRepository(demoSessionStore: store, now: { now })
    }

    @Test func availabilityRejectsASlotThatAlreadyStartedToday() async throws {
        let repository = makeRepository()

        #expect(try await repository.checkAvailability(
            area: .partyRoom,
            date: today,
            startTime: "09:00",
            endTime: "10:00"
        ) == false)
        #expect(try await repository.checkAvailability(
            area: .partyRoom,
            date: today,
            startTime: "19:00",
            endTime: "20:00"
        ))
    }

    @Test func creationRejectsAPastSlotAndAcceptsAFutureSlotToday() async throws {
        let repository = makeRepository()

        await #expect(throws: (any Error).self) {
            try await repository.createReservation(
                Reservation(area: .partyRoom, date: today, startTime: "09:00", endTime: "10:00")
            )
        }

        let created = try await repository.createReservation(
            Reservation(area: .partyRoom, date: today, startTime: "19:00", endTime: "20:00")
        )
        #expect(!created.reservationCode.isEmpty)
    }

    @Test func dashboardAndListAgreeOnTodaysUpcomingReservations() async throws {
        let evening = Reservation(area: .partyRoom, date: today, startTime: "19:00", endTime: "23:00", status: .confirmed)
        let morning = Reservation(area: .pool, date: today, startTime: "09:00", endTime: "10:00", status: .confirmed)
        let cancelled = Reservation(area: .gym, date: today, startTime: "20:00", endTime: "21:00", status: .cancelled)
        let repository = makeRepository(reservations: [morning, cancelled, evening])
        let now = now
        let useCase = ReservationsUseCase(now: { now })

        let dashboard = try await repository.getUpcomingReservations()
        let all = try await repository.getReservations()

        #expect(dashboard.map(\.id) == [evening.id])
        #expect(useCase.getUpcomingReservations(from: all).map(\.id) == [evening.id])
        #expect(useCase.getReservationHistory(from: all).map(\.id) == [cancelled.id, morning.id])
    }

    @Test func reservationStaysUpcomingUntilItEnds() async throws {
        let calendar = Calendar.current
        let reservation = Reservation(area: .partyRoom, date: today, startTime: "19:00", endTime: "23:00", status: .confirmed)
        let duringBooking = try #require(calendar.date(bySettingHour: 21, minute: 0, second: 0, of: today))
        let afterBooking = try #require(calendar.date(bySettingHour: 23, minute: 30, second: 0, of: today))

        #expect(reservation.startDate == calendar.date(bySettingHour: 19, minute: 0, second: 0, of: today))
        #expect(reservation.isUpcoming(asOf: duringBooking))
        #expect(reservation.isUpcoming(asOf: afterBooking) == false)
    }
}
