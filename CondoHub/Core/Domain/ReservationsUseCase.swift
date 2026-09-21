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
    func getAvailableTimeSlots(for area: ReservationArea, date: Date) -> [String]
    func isTimeSlotAvailable(for area: ReservationArea, date: Date, time: String) -> Bool
    func getReservationStatusMessage(for reservation: Reservation) -> String
}

class ReservationsUseCase: ReservationsUseCaseProtocol {
    
    func getUpcomingReservations(from reservations: [Reservation]) -> [Reservation] {
        let now = Date()
        return reservations.filter { $0.date >= now }
            .sorted { $0.date < $1.date }
    }
    
    func getAvailableTimeSlots(for area: ReservationArea, date: Date) -> [String] {
        // TODO: Implement actual time slot logic based on area availability
        let slots = [
            "08:00", "09:00", "10:00", "11:00", "14:00", "15:00", "16:00", "17:00", "18:00", "19:00", "20:00"
        ]
        return slots
    }
    
    func isTimeSlotAvailable(for area: ReservationArea, date: Date, time: String) -> Bool {
        // TODO: Implement actual availability check
        return true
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