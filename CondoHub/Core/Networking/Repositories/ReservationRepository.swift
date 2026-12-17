//
//  ReservationRepository.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation

protocol ReservationRepositoryProtocol {
    func getReservations() async throws -> [Reservation]
    func getReservation(id: UUID) async throws -> Reservation
    func createReservation(_ reservation: Reservation) async throws -> Reservation
    func cancelReservation(id: UUID) async throws
    func getUpcomingReservations() async throws -> [Reservation]
    func checkAvailability(area: ReservationArea, date: Date, startTime: String, endTime: String) async throws -> Bool
}

class MockReservationRepository: ReservationRepositoryProtocol {
    private let remoteDataSource: ReservationRemoteDataSourceProtocol
    private let demoSessionStore: DemoSessionStore?
    private var localReservations: [Reservation] = []
    private var hasLoaded = false
    
    init(
        remoteDataSource: ReservationRemoteDataSourceProtocol = ReservationRemoteDataSource(),
        demoSessionStore: DemoSessionStore? = nil
    ) {
        self.remoteDataSource = remoteDataSource
        self.demoSessionStore = demoSessionStore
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
        guard isValidTimeRange(startTime: reservation.startTime, endTime: reservation.endTime),
              isWithinOpeningHours(area: reservation.area, startTime: reservation.startTime, endTime: reservation.endTime),
              Calendar.current.startOfDay(for: reservation.date) >= Calendar.current.startOfDay(for: Date()),
              try await checkAvailability(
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
        let startOfToday = Calendar.current.startOfDay(for: Date())
        return reservations.filter {
            $0.date >= startOfToday && ($0.status == .confirmed || $0.status == .pending)
        }
    }
    
    func checkAvailability(area: ReservationArea, date: Date, startTime: String, endTime: String) async throws -> Bool {
        guard isValidTimeRange(startTime: startTime, endTime: endTime),
              isWithinOpeningHours(area: area, startTime: startTime, endTime: endTime) else {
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
        guard let t1 = minutesSinceMidnight(start1),
              let t2 = minutesSinceMidnight(end1),
              let t3 = minutesSinceMidnight(start2),
              let t4 = minutesSinceMidnight(end2) else {
            return false
        }
        return t1 < t4 && t3 < t2
    }

    private func isValidTimeRange(startTime: String, endTime: String) -> Bool {
        guard let start = minutesSinceMidnight(startTime),
              let end = minutesSinceMidnight(endTime) else {
            return false
        }
        return start < end
    }

    private func isWithinOpeningHours(area: ReservationArea, startTime: String, endTime: String) -> Bool {
        let openingTimes = area.openingHours
            .split(separator: "-")
            .map { $0.trimmingCharacters(in: .whitespaces) }
        guard openingTimes.count == 2,
              let opening = minutesSinceMidnight(openingTimes[0]),
              let closing = minutesSinceMidnight(openingTimes[1]),
              let start = minutesSinceMidnight(startTime),
              let end = minutesSinceMidnight(endTime) else {
            return false
        }
        return start >= opening && end <= closing
    }

    private func minutesSinceMidnight(_ value: String) -> Int? {
        let components = value.split(separator: ":")
        guard components.count == 2,
              let hour = Int(components[0]),
              let minute = Int(components[1]),
              (0...23).contains(hour),
              (0...59).contains(minute) else {
            return nil
        }
        return hour * 60 + minute
    }
    
    private func generateReservationCode() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMdd"
        let dateStr = formatter.string(from: Date())
        let random = Int.random(in: 100...999)
        return "RES\(dateStr)\(random)"
    }
}
