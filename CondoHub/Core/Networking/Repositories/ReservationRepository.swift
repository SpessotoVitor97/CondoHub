//
//  ReservationRepository.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation

struct ReservationBookedSlot: Equatable, Hashable, Sendable {
    let startTime: String
    let endTime: String
}

protocol ReservationRepositoryProtocol {
    func facilityTimeZone() async -> TimeZone
    func getReservations() async throws -> [Reservation]
    func getReservation(id: UUID) async throws -> Reservation
    func createReservation(_ reservation: Reservation) async throws -> Reservation
    func cancelReservation(id: UUID) async throws
    func getUpcomingReservations() async throws -> [Reservation]
    func checkAvailability(area: ReservationArea, date: Date, startTime: String, endTime: String) async throws -> Bool
    func getBookedSlots(area: ReservationArea, date: Date) async throws -> [ReservationBookedSlot]
}

extension ReservationRepositoryProtocol {
    func facilityTimeZone() async -> TimeZone {
        .current
    }

    func getBookedSlots(area: ReservationArea, date: Date) async throws -> [ReservationBookedSlot] {
        let reservations = try await getReservations()
        return reservations
            .filter { reservation in
                reservation.area == area &&
                Calendar.current.isDate(reservation.date, inSameDayAs: date) &&
                (reservation.status == .confirmed || reservation.status == .pending)
            }
            .map { ReservationBookedSlot(startTime: $0.startTime, endTime: $0.endTime) }
            .sorted { $0.startTime < $1.startTime }
    }
}

class MockReservationRepository: ReservationRepositoryProtocol {
    private let remoteDataSource: ReservationRemoteDataSourceProtocol
    private let demoSessionStore: DemoSessionStore?
    private let now: () -> Date
    private var localReservations: [Reservation] = []
    private var hasLoaded = false
    
    init(
        remoteDataSource: ReservationRemoteDataSourceProtocol = ReservationRemoteDataSource(),
        demoSessionStore: DemoSessionStore? = nil,
        now: @escaping () -> Date = Date.init
    ) {
        self.remoteDataSource = remoteDataSource
        self.demoSessionStore = demoSessionStore
        self.now = now
    }
    
    func getReservations() async throws -> [Reservation] {
        if let demoSessionStore {
            return demoSessionStore.reservations
        }
        if !hasLoaded {
            localReservations = try await remoteDataSource.fetchReservations()
            hasLoaded = true
        }
        return localReservations
    }
    
    func getReservation(id: UUID) async throws -> Reservation {
        let reservations = try await getReservations()
        guard let reservation = reservations.first(where: { $0.id == id }) else {
            throw NSError(domain: "ReservationRepository", code: 404, userInfo: [NSLocalizedDescriptionKey: "Reservation not found"])
        }
        return reservation
    }
    
    func createReservation(_ reservation: Reservation) async throws -> Reservation {
        _ = try await getReservations()
        guard try await checkAvailability(
            area: reservation.area,
            date: reservation.date,
            startTime: reservation.startTime,
            endTime: reservation.endTime
        ) else {
            throw NSError(
                domain: "ReservationRepository",
                code: 409,
                userInfo: [NSLocalizedDescriptionKey: "O horário selecionado não está disponível."]
            )
        }

        let newReservation = reservation
        newReservation.reservationCode = generateReservationCode()
        if let demoSessionStore {
            demoSessionStore.reservations.insert(newReservation, at: 0)
        } else {
            localReservations.insert(newReservation, at: 0)
        }
        return newReservation
    }
    
    func cancelReservation(id: UUID) async throws {
        let reservations = try await getReservations()
        guard let index = reservations.firstIndex(where: { $0.id == id }) else {
            throw NSError(domain: "ReservationRepository", code: 404, userInfo: [NSLocalizedDescriptionKey: "Reservation not found"])
        }
        if let demoSessionStore {
            demoSessionStore.reservations[index].status = .cancelled
        } else {
            localReservations[index].status = .cancelled
        }
    }
    
    func getUpcomingReservations() async throws -> [Reservation] {
        let reservations = try await getReservations()
        return ReservationSchedule.upcoming(reservations, asOf: now())
    }
    
    func checkAvailability(area: ReservationArea, date: Date, startTime: String, endTime: String) async throws -> Bool {
        guard isValidTimeRange(startTime: startTime, endTime: endTime),
              isWithinOpeningHours(area: area, startTime: startTime, endTime: endTime),
              let start = ReservationSchedule.date(on: date, time: startTime),
              start >= now() else {
            return false
        }

        let reservations = try await getReservations()
        let conflicting = reservations.filter { reservation in
            reservation.area == area &&
            Calendar.current.isDate(reservation.date, inSameDayAs: date) &&
            (reservation.status == .confirmed || reservation.status == .pending) &&
            isTimeOverlapping(start1: startTime, end1: endTime, start2: reservation.startTime, end2: reservation.endTime)
        }
        return conflicting.isEmpty
    }
    
    private func isTimeOverlapping(start1: String, end1: String, start2: String, end2: String) -> Bool {
        guard let t1 = ReservationSchedule.minutesSinceMidnight(start1),
              let t2 = ReservationSchedule.minutesSinceMidnight(end1),
              let t3 = ReservationSchedule.minutesSinceMidnight(start2),
              let t4 = ReservationSchedule.minutesSinceMidnight(end2) else {
            return false
        }
        return t1 < t4 && t3 < t2
    }

    private func isValidTimeRange(startTime: String, endTime: String) -> Bool {
        guard let start = ReservationSchedule.minutesSinceMidnight(startTime),
              let end = ReservationSchedule.minutesSinceMidnight(endTime) else {
            return false
        }
        return start < end
    }

    private func isWithinOpeningHours(area: ReservationArea, startTime: String, endTime: String) -> Bool {
        let openingTimes = area.openingHours
            .split(separator: "-")
            .map { $0.trimmingCharacters(in: .whitespaces) }
        guard openingTimes.count == 2,
              let opening = ReservationSchedule.minutesSinceMidnight(openingTimes[0]),
              let closing = ReservationSchedule.minutesSinceMidnight(openingTimes[1]),
              let start = ReservationSchedule.minutesSinceMidnight(startTime),
              let end = ReservationSchedule.minutesSinceMidnight(endTime) else {
            return false
        }
        return start >= opening && end <= closing
    }

    private func generateReservationCode() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMdd"
        let dateStr = formatter.string(from: Date())
        let random = Int.random(in: 100...999)
        return "RES\(dateStr)\(random)"
    }
}
