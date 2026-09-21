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
    private var localReservations: [Reservation] = []
    
    init(remoteDataSource: ReservationRemoteDataSourceProtocol = ReservationRemoteDataSource()) {
        self.remoteDataSource = remoteDataSource
    }
    
    func getReservations() async throws -> [Reservation] {
        let remoteReservations = try await remoteDataSource.fetchReservations()
        localReservations = remoteReservations
        return localReservations
    }
    
    func getReservation(id: UUID) async throws -> Reservation {
        guard let reservation = localReservations.first(where: { $0.id == id }) else {
            throw NSError(domain: "ReservationRepository", code: 404, userInfo: [NSLocalizedDescriptionKey: "Reservation not found"])
        }
        return reservation
    }
    
    func createReservation(_ reservation: Reservation) async throws -> Reservation {
        let newReservation = reservation
        newReservation.reservationCode = generateReservationCode()
        localReservations.append(newReservation)
        return newReservation
    }
    
    func cancelReservation(id: UUID) async throws {
        guard let index = localReservations.firstIndex(where: { $0.id == id }) else {
            throw NSError(domain: "ReservationRepository", code: 404, userInfo: [NSLocalizedDescriptionKey: "Reservation not found"])
        }
        localReservations[index].status = .cancelled
    }
    
    func getUpcomingReservations() async throws -> [Reservation] {
        let now = Date()
        return localReservations.filter { $0.date >= now && $0.status == .confirmed }
    }
    
    func checkAvailability(area: ReservationArea, date: Date, startTime: String, endTime: String) async throws -> Bool {
        // Check if there's any conflicting reservation
        let conflicting = localReservations.filter { reservation in
            reservation.area == area &&
            reservation.date == date &&
            reservation.status == .confirmed &&
            isTimeOverlapping(start1: startTime, end1: endTime, start2: reservation.startTime, end2: reservation.endTime)
        }
        return conflicting.isEmpty
    }
    
    private func isTimeOverlapping(start1: String, end1: String, start2: String, end2: String) -> Bool {
        let formatter = DateFormatter()
        formatter.dateFormat = "HH:mm"
        
        guard let t1 = formatter.date(from: start1),
              let t2 = formatter.date(from: end1),
              let t3 = formatter.date(from: start2),
              let t4 = formatter.date(from: end2) else {
            return false
        }
        
        return t1 < t4 && t3 < t2
    }
    
    private func generateReservationCode() -> String {
        let formatter = DateFormatter()
        formatter.dateFormat = "yyyyMMdd"
        let dateStr = formatter.string(from: Date())
        let random = Int.random(in: 100...999)
        return "RES\(dateStr)\(random)"
    }
}
