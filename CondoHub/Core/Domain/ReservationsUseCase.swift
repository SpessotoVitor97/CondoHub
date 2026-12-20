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
        guard let (opening, closing) = openingMinutes(for: area) else { return [] }

        return stride(from: opening, to: closing, by: 30).map { minutes in
            String(format: "%02d:%02d", minutes / 60, minutes % 60)
        }
    }

    func isTimeSlotAvailable(for area: ReservationArea, date: Date, time: String) -> Bool {
        guard let (opening, closing) = openingMinutes(for: area),
              let timeMinutes = ReservationSchedule.minutesSinceMidnight(time) else {
            return false
        }
        return timeMinutes >= opening && timeMinutes < closing
    }

    private func openingMinutes(for area: ReservationArea) -> (Int, Int)? {
        let values = area.openingHours
            .split(separator: "-")
            .map { $0.trimmingCharacters(in: .whitespaces) }
        guard values.count == 2,
              let opening = ReservationSchedule.minutesSinceMidnight(values[0]),
              let closing = ReservationSchedule.minutesSinceMidnight(values[1]),
              opening < closing else {
            return nil
        }
        return (opening, closing)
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