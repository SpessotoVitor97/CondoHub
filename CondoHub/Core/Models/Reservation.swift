//
//  Reservation.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation
import SwiftData

// DTO for JSON decoding
struct ReservationDTO: Codable {
    let id: UUID
    let facilityName: String
    let reservationDate: String
    let endTime: String
    let status: String
    let numberOfPeople: Int
    let residentName: String
    let notes: String?
    
    func toModel() -> Reservation {
        let dateFormatter = ISO8601DateFormatter()
        let reservationDate = dateFormatter.date(from: self.reservationDate) ?? Date()
        let endTimeDate = dateFormatter.date(from: self.endTime) ?? Date()
        
        // Map facility name to area
        let area: ReservationArea
        switch facilityName.lowercased() {
        case "swimming pool", "pool":
            area = .pool
        case "tennis court", "sports court":
            area = .sportsCourt
        case "gym":
            area = .gym
        case "party room":
            area = .partyRoom
        default:
            area = .pool
        }
        
        // Map status
        let reservationStatus: ReservationStatus
        switch status.lowercased() {
        case "confirmed":
            reservationStatus = .confirmed
        case "pending":
            reservationStatus = .pending
        case "cancelled":
            reservationStatus = .cancelled
        case "completed":
            reservationStatus = .completed
        default:
            reservationStatus = .pending
        }
        
        let startTime = dateFormatter.string(from: reservationDate)
        let endTime = dateFormatter.string(from: endTimeDate)
        
        return Reservation(
            id: id,
            area: area,
            date: reservationDate,
            startTime: String(startTime.prefix(5)),
            endTime: String(endTime.prefix(5)),
            status: reservationStatus,
            reservationCode: "",
            fee: area.fee
        )
    }
}

@Model
final class Reservation {
    var id: UUID
    var area: ReservationArea
    var date: Date
    var startTime: String
    var endTime: String
    var status: ReservationStatus
    var reservationCode: String
    var fee: Double
    
    init(id: UUID = UUID(), area: ReservationArea, date: Date, startTime: String, endTime: String, status: ReservationStatus = .confirmed, reservationCode: String = "", fee: Double = 0.0) {
        self.id = id
        self.area = area
        self.date = date
        self.startTime = startTime
        self.endTime = endTime
        self.status = status
        self.reservationCode = reservationCode
        self.fee = fee
    }
}

enum ReservationArea: String, Codable, CaseIterable {
    case partyRoom = "party_room"
    case bbqArea = "bbq_area"
    case pool = "pool"
    case gym = "gym"
    case meetingRoom = "meeting_room"
    case sportsCourt = "sports_court"
    case coworking = "coworking"
    
    var displayName: String {
        switch self {
        case .partyRoom: return "Salão de festas"
        case .bbqArea: return "Área de churrasco"
        case .pool: return "Piscina"
        case .gym: return "Academia"
        case .meetingRoom: return "Sala de reunião"
        case .sportsCourt: return "Quadra esportiva"
        case .coworking: return "Coworking"
        }
    }
    
    var iconName: String {
        switch self {
        case .partyRoom: return "party.popper"
        case .bbqArea: return "flame"
        case .pool: return "drop"
        case .gym: return "figure.strengthtraining.traditional"
        case .meetingRoom: return "person.2"
        case .sportsCourt: return "tennis.racket"
        case .coworking: return "laptopcomputer"
        }
    }
    
    var capacity: Int {
        switch self {
        case .partyRoom: return 50
        case .bbqArea: return 30
        case .pool: return 20
        case .gym: return 15
        case .meetingRoom: return 10
        case .sportsCourt: return 20
        case .coworking: return 25
        }
    }
    
    var openingHours: String {
        switch self {
        case .partyRoom: return "09:00 - 23:00"
        case .bbqArea: return "10:00 - 22:00"
        case .pool: return "06:00 - 22:00"
        case .gym: return "05:00 - 23:00"
        case .meetingRoom: return "08:00 - 20:00"
        case .sportsCourt: return "07:00 - 22:00"
        case .coworking: return "08:00 - 20:00"
        }
    }
    
    var fee: Double {
        switch self {
        case .partyRoom: return 150.0
        case .bbqArea: return 100.0
        case .pool: return 0.0
        case .gym: return 0.0
        case .meetingRoom: return 50.0
        case .sportsCourt: return 80.0
        case .coworking: return 0.0
        }
    }
}

enum ReservationStatus: String, Codable, CaseIterable {
    case pending = "pending"
    case confirmed = "confirmed"
    case cancelled = "cancelled"
    case completed = "completed"
    
    var displayName: String {
        switch self {
        case .pending: return "Pendente"
        case .confirmed: return "Confirmado"
        case .cancelled: return "Cancelado"
        case .completed: return "Concluído"
        }
    }
}
