//
//  APIDTOs.swift
//  CondoHub
//

import Foundation

// MARK: - Auth & User

struct APILoginRequest: Encodable {
    let email: String
    let password: String
}

struct APILoginResponse: Decodable {
    let accessToken: String
    let tokenType: String
    let expiresIn: Int
    let user: APIUserDTO
}

struct APIUserDTO: Codable {
    let id: UUID
    let name: String
    let email: String
    let phone: String
    let role: UserRole
    let avatar: String?
    let apartmentId: UUID?
    let isVerified: Bool?
    let isFaceIDEnabled: Bool

    func toModel(pin: String? = nil) -> User {
        User(
            id: id,
            name: name,
            email: email,
            phone: phone,
            role: role,
            avatar: avatar,
            apartmentId: apartmentId,
            isFaceIDEnabled: isFaceIDEnabled,
            pin: pin
        )
    }

    func toPersistedUser() -> PersistedUser {
        PersistedUser(from: toModel())
    }
}

struct APIUpdateProfileRequest: Encodable {
    let name: String?
    let phone: String?
    let avatar: String?
    let isFaceIDEnabled: Bool?
}

// MARK: - Apartment & Household

struct APIHouseholdMemberDTO: Decodable {
    let id: UUID
    let name: String
    let relationship: String
    let apartmentId: UUID?

    func toModel() -> HouseholdMember {
        HouseholdMember(id: id, name: name, relationship: relationship, apartmentId: apartmentId)
    }
}

struct APIPetDTO: Decodable {
    let id: UUID
    let name: String
    let species: String
    let apartmentId: UUID?

    func toModel() -> Pet {
        Pet(id: id, name: name, species: species, apartmentId: apartmentId)
    }
}

struct APIVehicleDTO: Decodable {
    let id: UUID
    let licensePlate: String
    let model: String
    let color: String
    let parkingSpace: String?
    let apartmentId: UUID?

    func toModel() -> Vehicle {
        Vehicle(
            id: id,
            licensePlate: licensePlate,
            model: model,
            color: color,
            parkingSpace: parkingSpace,
            apartmentId: apartmentId
        )
    }
}

struct APIApartmentDTO: Decodable {
    let id: UUID
    let number: String
    let building: String
    let floor: Int
    let parkingSpaces: [String]
    let storageUnit: String?
    let householdMembers: [APIHouseholdMemberDTO]?
    let pets: [APIPetDTO]?
    let vehicles: [APIVehicleDTO]?

    func toModel() -> Apartment {
        let apartment = Apartment(
            id: id,
            number: number,
            building: building,
            floor: floor,
            parkingSpaces: parkingSpaces,
            storageUnit: storageUnit
        )
        apartment.householdMembers = householdMembers?.map { $0.toModel() }
        apartment.pets = pets?.map { $0.toModel() }
        apartment.vehicles = vehicles?.map { $0.toModel() }
        return apartment
    }
}

struct APIUpdateApartmentRequest: Encodable {
    let number: String
    let building: String
    let floor: Int
    let parkingSpaces: [String]
    let storageUnit: String?
}

// MARK: - Visitors

struct APIVisitorDTO: Decodable {
    let id: UUID
    let name: String
    let phone: String
    let arrivalDate: String
    let expirationDate: String
    let vehicle: String?
    let accessCode: String
    let status: VisitorStatus
    let visitorType: VisitorType
    let notes: String?

    func toModel() throws -> Visitor {
        Visitor(
            id: id,
            name: name,
            phone: phone,
            arrivalDate: try APIDateCodec.parseDateTime(arrivalDate),
            expirationDate: try APIDateCodec.parseDateTime(expirationDate),
            vehicle: vehicle,
            accessCode: accessCode,
            status: status,
            visitorType: visitorType,
            notes: notes
        )
    }
}

struct APICreateVisitorRequest: Encodable {
    let apartmentId: String?
    let name: String
    let phone: String
    let arrivalDate: String
    let expirationDate: String
    let vehicle: String?
    let accessCode: String
    let visitorType: VisitorType
    let notes: String?

    init(
        apartmentId: String? = nil,
        name: String,
        phone: String,
        arrivalDate: String,
        expirationDate: String,
        vehicle: String?,
        accessCode: String,
        visitorType: VisitorType,
        notes: String?
    ) {
        self.apartmentId = apartmentId
        self.name = name
        self.phone = phone
        self.arrivalDate = arrivalDate
        self.expirationDate = expirationDate
        self.vehicle = vehicle
        self.accessCode = accessCode
        self.visitorType = visitorType
        self.notes = notes
    }
}

struct APIUpdateVisitorRequest: Encodable {
    let name: String?
    let phone: String?
    let arrivalDate: String?
    let expirationDate: String?
    let vehicle: String?
    let notes: String?
    let status: VisitorStatus?
}

// MARK: - Deliveries

struct APIDeliveryDTO: Decodable {
    let id: UUID
    let company: String
    let trackingNumber: String
    let receivedAt: String
    let pickupAt: String?
    let status: DeliveryStatus
    let recipientName: String?
    let packageType: String?
    let notes: String?

    func toModel() throws -> Delivery {
        Delivery(
            id: id,
            company: company,
            trackingNumber: trackingNumber,
            receivedAt: try APIDateCodec.parseDateTime(receivedAt),
            status: status,
            pickupAt: try APIDateCodec.parseOptionalDateTime(pickupAt)
        )
    }
}

struct APICreateDeliveryRequest: Encodable {
    let apartmentId: String?
    let company: String
    let trackingNumber: String
    let receivedAt: String
    let pickupAt: String?
    let status: DeliveryStatus?
    let recipientName: String
    let packageType: String
    let notes: String?
}

struct APIUpdateDeliveryRequest: Encodable {
    let status: DeliveryStatus
    let pickupAt: String?
}

// MARK: - Payments

struct APIPaymentDTO: Decodable {
    let id: UUID
    let referenceMonth: String
    let amount: Double
    let dueDate: String
    let paidDate: String?
    let status: PaymentStatus
    let paymentMethod: PaymentMethod?

    func toModel() throws -> Payment {
        Payment(
            id: id,
            referenceMonth: referenceMonth,
            amount: amount,
            dueDate: try APIDateCodec.parseDateTime(dueDate),
            paidDate: try APIDateCodec.parseOptionalDateTime(paidDate),
            status: status,
            paymentMethod: paymentMethod
        )
    }
}

struct APICreatePaymentRequest: Encodable {
    let apartmentId: String?
    let referenceMonth: String
    let amount: Double
    let dueDate: String
    let paidDate: String?
    let status: PaymentStatus?
    let paymentMethod: PaymentMethod?
}

struct APIUpdatePaymentRequest: Encodable {
    let status: PaymentStatus
    let paidDate: String?
    let paymentMethod: PaymentMethod?
}

// MARK: - Reservations

struct APIReservationDTO: Decodable {
    let id: UUID
    let area: ReservationArea
    let date: String
    let startTime: String
    let endTime: String
    let status: ReservationStatus
    let reservationCode: String
    let fee: Double
    let numberOfPeople: Int?
    let residentName: String?
    let notes: String?

    func toModel(timeZone: TimeZone) throws -> Reservation {
        let reservation = Reservation(
            id: id,
            area: area,
            date: try APIDateCodec.parseDateOnly(date, timeZone: timeZone),
            startTime: startTime,
            endTime: endTime,
            status: status,
            reservationCode: reservationCode,
            fee: fee
        )
        reservation.facilityTimeZone = timeZone
        return reservation
    }
}

struct APIReservationBookedSlotDTO: Decodable {
    let startTime: String
    let endTime: String

    func toModel() -> ReservationBookedSlot {
        ReservationBookedSlot(startTime: startTime, endTime: endTime)
    }
}

struct APIReservationAvailabilityResponse: Decodable {
    let slots: [APIReservationBookedSlotDTO]

    private enum CodingKeys: String, CodingKey {
        case bookedSlots
        case slots
    }

    init(from decoder: Decoder) throws {
        if let singleArray = try? decoder.singleValueContainer().decode([APIReservationBookedSlotDTO].self) {
            self.slots = singleArray
            return
        }
        let container = try decoder.container(keyedBy: CodingKeys.self)
        if let booked = try container.decodeIfPresent([APIReservationBookedSlotDTO].self, forKey: .bookedSlots) {
            self.slots = booked
        } else if let slots = try container.decodeIfPresent([APIReservationBookedSlotDTO].self, forKey: .slots) {
            self.slots = slots
        } else {
            self.slots = []
        }
    }
}

struct APICreateReservationRequest: Encodable {
    let apartmentId: String?
    let area: ReservationArea
    let date: String
    let startTime: String
    let endTime: String
    let numberOfPeople: Int
    let notes: String?

    init(
        apartmentId: String? = nil,
        area: ReservationArea,
        date: String,
        startTime: String,
        endTime: String,
        numberOfPeople: Int,
        notes: String?
    ) {
        self.apartmentId = apartmentId
        self.area = area
        self.date = date
        self.startTime = startTime
        self.endTime = endTime
        self.numberOfPeople = numberOfPeople
        self.notes = notes
    }
}

struct APICancelStatusRequest<Status: Encodable>: Encodable {
    let status: Status
}

// MARK: - Maintenance

struct APIMaintenanceRequestDTO: Decodable {
    let id: UUID
    let category: MaintenanceCategory
    let title: String
    let requestDescription: String
    let priority: MaintenancePriority
    let createdAt: String
    let scheduledAt: String?
    let completedAt: String?
    let status: MaintenanceStatus
    let photos: [String]
    let staffComment: String?

    func toModel() throws -> MaintenanceRequest {
        MaintenanceRequest(
            id: id,
            category: category,
            title: title,
            requestDescription: requestDescription,
            priority: priority,
            createdAt: try APIDateCodec.parseDateTime(createdAt),
            scheduledAt: try APIDateCodec.parseOptionalDateTime(scheduledAt),
            status: status,
            photos: photos,
            staffComment: staffComment
        )
    }
}

struct APICreateMaintenanceRequest: Encodable {
    let apartmentId: String?
    let category: MaintenanceCategory
    let title: String
    let requestDescription: String
    let priority: MaintenancePriority
    let photos: [String]

    init(
        apartmentId: String? = nil,
        category: MaintenanceCategory,
        title: String,
        requestDescription: String,
        priority: MaintenancePriority,
        photos: [String]
    ) {
        self.apartmentId = apartmentId
        self.category = category
        self.title = title
        self.requestDescription = requestDescription
        self.priority = priority
        self.photos = photos
    }
}

struct APIUpdateMaintenanceRequest: Encodable {
    let title: String?
    let requestDescription: String?
    let photos: [String]?
    let status: MaintenanceStatus?
}

// MARK: - Announcements

struct APIAnnouncementDTO: Decodable {
    let id: UUID
    let title: String
    let body: String
    let category: AnnouncementCategory
    let createdAt: String
    let attachments: [String]
    let isRead: Bool

    func toModel() throws -> Announcement {
        Announcement(
            id: id,
            title: title,
            body: body,
            category: category,
            createdAt: try APIDateCodec.parseDateTime(createdAt),
            isRead: isRead,
            attachments: attachments
        )
    }
}

// MARK: - Documents

struct APIDocumentDTO: Decodable {
    let id: UUID
    let title: String
    let category: DocumentCategory
    let date: String
    let fileType: String
    let fileSize: Int
    let fileUrl: String?

    func toModel() throws -> Document {
        Document(
            id: id,
            title: title,
            category: category,
            date: try APIDateCodec.parseDateTime(date),
            fileType: fileType,
            fileSize: fileSize,
            fileUrl: fileUrl
        )
    }
}

// MARK: - Notifications

struct APINotificationDTO: Decodable {
    let id: UUID
    let title: String
    let body: String
    let date: String
    let type: NotificationType
    let isRead: Bool

    func toModel() throws -> AppNotification {
        AppNotification(
            id: id,
            title: title,
            body: body,
            date: try APIDateCodec.parseDateTime(date),
            type: type,
            isRead: isRead
        )
    }
}

struct APIUpdateNotificationRequest: Encodable {
    let isRead: Bool
}

// MARK: - Community Posts

struct APICommunityPostDTO: Decodable {
    let id: UUID
    let title: String
    let body: String
    let category: CommunityCategory
    let authorName: String
    let authorApartment: String
    let createdAt: String
    let isReported: Bool
    let imageUrl: String?

    func toModel() throws -> CommunityPost {
        CommunityPost(
            id: id,
            title: title,
            body: body,
            category: category,
            authorName: authorName,
            authorApartment: authorApartment,
            createdAt: try APIDateCodec.parseDateTime(createdAt),
            isReported: isReported,
            imageUrl: imageUrl
        )
    }
}

struct APICreateCommunityPostRequest: Encodable {
    let apartmentId: String?
    let title: String
    let body: String
    let category: CommunityCategory
    let imageUrl: String?

    init(
        apartmentId: String? = nil,
        title: String,
        body: String,
        category: CommunityCategory,
        imageUrl: String?
    ) {
        self.apartmentId = apartmentId
        self.title = title
        self.body = body
        self.category = category
        self.imageUrl = imageUrl
    }
}

struct APIReportCommunityPostRequest: Encodable {
    let isReported: Bool
}

// MARK: - Helpers

extension Optional where Wrapped == String {
    var trimmedNonEmpty: String? {
        guard let value = self?.trimmingCharacters(in: .whitespacesAndNewlines), !value.isEmpty else {
            return nil
        }
        return value
    }
}
