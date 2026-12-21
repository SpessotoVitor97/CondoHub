//
//  DemoSessionStore.swift
//  CondoHub
//

import Foundation

/// Session-scoped state for the scripted, mock-backed product demo.
final class DemoSessionStore {
    var currentUser: User
    var apartment: Apartment
    var visitors: [Visitor]
    var deliveries: [Delivery]
    var maintenanceRequests: [MaintenanceRequest]
    var payments: [Payment]
    var reservations: [Reservation]

    init(now: Date = Date()) {
        currentUser = MockDataFactory.createMockUser()
        apartment = MockDataFactory.createMockApartment()
        visitors = []
        deliveries = []
        maintenanceRequests = []
        payments = []
        reservations = []
        reset(now: now)
    }

    func reset(now: Date = Date()) {
        currentUser = MockDataFactory.createMockUser()
        apartment = MockDataFactory.createMockApartment()
        visitors = MockDataFactory.createMockVisitors(now: now)
        deliveries = MockDataFactory.createMockDeliveries(now: now)
        maintenanceRequests = MockDataFactory.createMockMaintenanceRequests(now: now)
        payments = MockDataFactory.createMockPayments(now: now)
        reservations = MockDataFactory.createMockReservations(now: now)
    }
}
