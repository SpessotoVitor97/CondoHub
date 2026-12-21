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
    func getBookedSlots(area: ReservationArea, date: Date) async throws -> [ReservationBookedSlot]
}

extension ReservationRepositoryProtocol {
    func getBookedSlots(area: ReservationArea, date: Date) async throws -> [ReservationBookedSlot] {
        let reservations = try await getReservations()
        return ReservationSchedule.bookedSlots(from: reservations, for: area, on: date)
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
        guard let range = ReservationSchedule.proposedRange(
            for: area, on: date, startTime: startTime, endTime: endTime, asOf: now()
        ) else {
            return false
        }

        let bookedSlots = try await getBookedSlots(area: area, date: date)
        return !ReservationSchedule.hasConflict(with: range, in: bookedSlots)
    }

    private func generateReservationCode() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMdd"
        let dateStr = formatter.string(from: Date())
        let random = Int.random(in: 100...999)
        return "RES\(dateStr)\(random)"
    }
}
