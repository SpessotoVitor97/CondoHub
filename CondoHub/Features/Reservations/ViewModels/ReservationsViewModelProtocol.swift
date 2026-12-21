//
//  ReservationsViewModelProtocol.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation
import SwiftUI

/// Protocol for Reservations ViewModel
/// Follows Dependency Inversion Principle: high-level modules depend on abstractions
@MainActor
protocol ReservationsViewModelProtocol: ObservableObject {
    var isLoading: Bool { get }
    var reservations: [Reservation] { get }
    var selectedReservation: Reservation? { get }
    var showingAddReservation: Bool { get }
    var showingDeleteAlert: Bool { get }
    var reservationToDelete: Reservation? { get }
    var error: AppError? { get }
    
    func loadReservations() async
    func getUpcomingReservations() -> [Reservation]
    func getReservationHistory() -> [Reservation]
    func getAvailableTimeSlots(for area: ReservationArea, date: Date) -> [String]
    func getEndTimeOptions(for area: ReservationArea, startTime: String) -> [String]
    func makeFormConfiguration() -> ReservationFormConfiguration
    func isTimeSlotAvailable(for area: ReservationArea, date: Date, time: String) -> Bool
    func checkAvailability(for area: ReservationArea, date: Date, startTime: String, endTime: String) async -> Bool
    func addReservation(_ reservation: Reservation) async -> Reservation?
    func cancelReservation(_ reservation: Reservation?) async
    func selectReservation(_ reservation: Reservation)
    func clearError()
}