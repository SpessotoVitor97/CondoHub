//
//  ReservationsViewModel.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation
import SwiftUI
import Combine

struct ReservationFormConfiguration: Equatable {
    let area: ReservationArea
    let date: Date
    let startTime: String
    let endTime: String
    let isDemo: Bool
}

/// ViewModel for reservations screen
/// Follows Single Responsibility Principle: only handles reservation-related state and logic
@MainActor
class ReservationsViewModel: ReservationsViewModelProtocol {
    // MARK: - Published Properties
    @Published var isLoading = false
    @Published var reservations: [Reservation] = []
    @Published var selectedReservation: Reservation?
    @Published var showingAddReservation = false
    @Published var showingDeleteAlert = false
    @Published var reservationToDelete: Reservation?
    @Published var error: AppError?

    // MARK: - Dependencies
    private let reservationRepository: ReservationRepositoryProtocol
    private let reservationsUseCase: ReservationsUseCaseProtocol
    private let formConfiguration: () -> ReservationFormConfiguration

    // MARK: - Initialization
    init(
        reservationRepository: ReservationRepositoryProtocol,
        reservationsUseCase: ReservationsUseCaseProtocol,
        formConfiguration: @escaping () -> ReservationFormConfiguration
    ) {
        self.reservationRepository = reservationRepository
        self.reservationsUseCase = reservationsUseCase
        self.formConfiguration = formConfiguration
    }

    // MARK: - Public Methods
    func loadReservations() async {
        isLoading = true
        error = nil

        do {
            reservations = try await reservationRepository.getReservations()
        } catch {
            self.error = .dataError("Não foi possível carregar as reservas")
        }

        isLoading = false
    }

    func getUpcomingReservations() -> [Reservation] {
        return reservationsUseCase.getUpcomingReservations(from: reservations)
    }

    func getReservationHistory() -> [Reservation] {
        return reservationsUseCase.getReservationHistory(from: reservations)
    }

    func getAvailableTimeSlots(for area: ReservationArea, date: Date) -> [String] {
        return reservationsUseCase.getAvailableTimeSlots(for: area, date: date)
    }

    func getEndTimeOptions(for area: ReservationArea, startTime: String) -> [String] {
        reservationsUseCase.getEndTimeOptions(for: area, startTime: startTime)
    }

    func makeFormConfiguration() -> ReservationFormConfiguration {
        formConfiguration()
    }

    func isTimeSlotAvailable(for area: ReservationArea, date: Date, time: String) -> Bool {
        return reservationsUseCase.isTimeSlotAvailable(for: area, date: date, time: time)
    }

    func getBookedSlots(for area: ReservationArea, date: Date) async -> [ReservationBookedSlot] {
        do {
            return try await reservationRepository.getBookedSlots(area: area, date: date)
        } catch {
            return []
        }
    }

    func checkAvailability(
        for area: ReservationArea,
        date: Date,
        startTime: String,
        endTime: String
    ) async -> Bool {
        do {
            return try await reservationRepository.checkAvailability(
                area: area,
                date: date,
                startTime: startTime,
                endTime: endTime
            )
        } catch {
            self.error = .dataError("Não foi possível verificar a disponibilidade")
            return false
        }
    }

    func addReservation(_ reservation: Reservation) async -> Reservation? {
        do {
            let added = try await reservationRepository.createReservation(reservation)
            reservations.insert(added, at: 0)
            return added
        } catch {
            self.error = .dataError("Não foi possível criar a reserva")
            return nil
        }
    }

    func cancelReservation(_ reservation: Reservation?) async {
        guard let reservation = reservation else { return }
        do {
            try await reservationRepository.cancelReservation(id: reservation.id)
            await loadReservations()
        } catch {
            self.error = .dataError("Não foi possível cancelar a reserva")
        }
    }

    func selectReservation(_ reservation: Reservation) {
        selectedReservation = reservation
    }

    func clearError() {
        error = nil
    }
}