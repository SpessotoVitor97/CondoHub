//
//  ReservationsUseCaseTests.swift
//  CondoHubTests
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation
import Testing
@testable import CondoHub

struct ReservationsUseCaseTests {
    let useCase = ReservationsUseCase()
    
    @Test func testGetUpcomingReservations() async throws {
        // Given
        let now = Date()
        let pastDate = Calendar.current.date(byAdding: .day, value: -1, to: now)!
        let futureDate = Calendar.current.date(byAdding: .day, value: 7, to: now)!
        
        let reservations = [
            Reservation(
                area: .partyRoom,
                date: pastDate,
                startTime: "19:00",
                endTime: "23:00",
                status: .completed
            ),
            Reservation(
                area: .bbqArea,
                date: futureDate,
                startTime: "18:00",
                endTime: "22:00",
                status: .confirmed
            ),
            Reservation(
                area: .pool,
                date: futureDate,
                startTime: "14:00",
                endTime: "18:00",
                status: .pending
            )
        ]
        
        // When
        let upcoming = useCase.getUpcomingReservations(from: reservations)
        
        // Then
        #expect(upcoming.count == 2)
        #expect(upcoming.allSatisfy { $0.date >= now })
    }
    
    @Test func testGetAvailableTimeSlots() async throws {
        // Given
        let area = ReservationArea.partyRoom
        let date = Date()
        
        // When
        let slots = useCase.getAvailableTimeSlots(for: area, date: date)
        
        // Then
        #expect(!slots.isEmpty)
        #expect(slots.contains("19:00"))
        #expect(slots.first == "09:00")
        #expect(slots.last == "22:30")
    }
    
    @Test func testIsTimeSlotAvailable() async throws {
        // Given
        let area = ReservationArea.partyRoom
        let date = Date()
        let time = "19:00"
        
        // When
        let isAvailable = useCase.isTimeSlotAvailable(for: area, date: date, time: time)
        
        // Then
        #expect(isAvailable == true)
        #expect(useCase.isTimeSlotAvailable(for: area, date: date, time: "08:00") == false)
    }
    
    @Test func testGetReservationStatusMessage() async throws {
        // Given
        let pendingReservation = Reservation(
            area: .partyRoom,
            date: Date(),
            startTime: "19:00",
            endTime: "23:00",
            status: .pending
        )
        
        let confirmedReservation = Reservation(
            area: .bbqArea,
            date: Date(),
            startTime: "18:00",
            endTime: "22:00",
            status: .confirmed
        )
        
        // When
        let pendingMessage = useCase.getReservationStatusMessage(for: pendingReservation)
        let confirmedMessage = useCase.getReservationStatusMessage(for: confirmedReservation)
        
        // Then
        #expect(pendingMessage.contains("Pendente"))
        #expect(confirmedMessage.contains("confirmada"))
    }
}