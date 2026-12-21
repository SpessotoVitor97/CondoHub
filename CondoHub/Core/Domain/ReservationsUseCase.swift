//
//  ReservationsUseCase.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation

/// Use case for reservations business logic
/// Follows Single Responsibility Principle: handles only reservation-related business operations
protocol ReservationsUseCaseProtocol {
    func getUpcomingReservations(from reservations: [Reservation]) -> [Reservation]
    func getReservationHistory(from reservations: [Reservation]) -> [Reservation]
    func getAvailableTimeSlots(for area: ReservationArea, date: Date) -> [String]
    func getEndTimeOptions(for area: ReservationArea, startTime: String) -> [String]
    func isTimeSlotAvailable(for area: ReservationArea, date: Date, time: String) -> Bool
    func getReservationStatusMessage(for reservation: Reservation) -> String
}

class ReservationsUseCase: ReservationsUseCaseProtocol {
    private let now: () -> Date

    init(now: @escaping () -> Date = Date.init) {
        self.now = now
    }

    func getUpcomingReservations(from reservations: [Reservation]) -> [Reservation] {
        ReservationSchedule.upcoming(reservations, asOf: now())
    }

    func getReservationHistory(from reservations: [Reservation]) -> [Reservation] {
        ReservationSchedule.history(reservations, asOf: now())
    }

    func getAvailableTimeSlots(for area: ReservationArea, date: Date) -> [String] {
        ReservationSchedule.startTimeOptions(for: area)
    }

    func getEndTimeOptions(for area: ReservationArea, startTime: String) -> [String] {
        ReservationSchedule.endTimeOptions(for: area, startTime: startTime)
    }

    func isTimeSlotAvailable(for area: ReservationArea, date: Date, time: String) -> Bool {
        ReservationSchedule.containsStartTime(time, for: area)
    }

    func getReservationStatusMessage(for reservation: Reservation) -> String {
        switch reservation.status {
        case .pending:
            return "Pendente de aprovação"
        case .confirmed:
            return "Reserva confirmada"
        case .cancelled:
            return "Reserva cancelada"
        case .completed:
            return "Reserva concluída"
        }
    }
}