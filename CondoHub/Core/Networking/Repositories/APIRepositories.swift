//
//  APIRepositories.swift
//  CondoHub
//

import Foundation

// MARK: - User Repository

final class APIUserRepository: UserRepositoryProtocol {
    private let apiClient: APIClientProtocol
    private let tokenStore: TokenStoreProtocol
    private let now: () -> Date

    init(
        apiClient: APIClientProtocol,
        tokenStore: TokenStoreProtocol,
        now: @escaping () -> Date = Date.init
    ) {
        self.apiClient = apiClient
        self.tokenStore = tokenStore
        self.now = now
    }

    func getCurrentUser() async throws -> User {
        let requestToken = tokenStore.loadSession()?.accessToken
        let dto: APIUserDTO = try await apiClient.get("users/me")
        let pin = tokenStore.loadPIN()
        let user = dto.toModel(pin: pin)
        if let requestToken,
           let existing = tokenStore.loadSession(),
           existing.accessToken == requestToken {
            let updated = PersistedAuthSession(
                accessToken: existing.accessToken,
                expiresAt: existing.expiresAt,
                user: dto.toPersistedUser()
            )
            tokenStore.saveSession(updated)
        }
        return user
    }

    func signIn(email: String, password: String) async throws -> User {
        let normalizedEmail = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()
        let response: APILoginResponse = try await apiClient.post(
            "auth/login",
            body: APILoginRequest(email: normalizedEmail, password: password),
            requiresAuth: false
        )
        let expiresAt = now().addingTimeInterval(TimeInterval(response.expiresIn))
        let session = PersistedAuthSession(
            accessToken: response.accessToken,
            expiresAt: expiresAt,
            user: response.user.toPersistedUser()
        )
        tokenStore.saveSession(session)
        return response.user.toModel(pin: tokenStore.loadPIN())
    }

    func signUp(name: String, email: String, phone: String, password: String) async throws -> User {
        throw APIError.forbidden("Contas são criadas pela administração do condomínio. Entre em contato com a portaria ou síndico.")
    }

    func signOut() async throws {
        tokenStore.clearSession()
        tokenStore.clearPIN()
    }

    func updateProfile(user: User) async throws -> User {
        let payload = APIUpdateProfileRequest(
            name: user.name.trimmingCharacters(in: .whitespacesAndNewlines),
            phone: user.phone.trimmingCharacters(in: .whitespacesAndNewlines),
            avatar: user.avatar.trimmedNonEmpty,
            isFaceIDEnabled: user.isFaceIDEnabled
        )
        let dto: APIUserDTO = try await apiClient.patch("users/me", body: payload)
        let updatedUser = dto.toModel(pin: tokenStore.loadPIN())
        if let existing = tokenStore.loadSession() {
            tokenStore.saveSession(
                PersistedAuthSession(
                    accessToken: existing.accessToken,
                    expiresAt: existing.expiresAt,
                    user: dto.toPersistedUser()
                )
            )
        }
        return updatedUser
    }

    func enableFaceID(user: User) async throws -> User {
        let payload = APIUpdateProfileRequest(
            name: nil,
            phone: nil,
            avatar: nil,
            isFaceIDEnabled: true
        )
        let dto: APIUserDTO = try await apiClient.patch("users/me", body: payload)
        let updatedUser = dto.toModel(pin: tokenStore.loadPIN())
        if let existing = tokenStore.loadSession() {
            tokenStore.saveSession(
                PersistedAuthSession(
                    accessToken: existing.accessToken,
                    expiresAt: existing.expiresAt,
                    user: dto.toPersistedUser()
                )
            )
        }
        return updatedUser
    }

    func setPIN(user: User, pin: String) async throws -> User {
        // PIN stays device-local per CondoHub-API contract
        tokenStore.savePIN(pin)
        user.pin = pin
        return user
    }
}

// MARK: - Apartment Repository

final class APIApartmentRepository: ApartmentRepositoryProtocol {
    private let apiClient: APIClientProtocol
    private let tokenStore: TokenStoreProtocol?

    init(apiClient: APIClientProtocol, tokenStore: TokenStoreProtocol? = nil) {
        self.apiClient = apiClient
        self.tokenStore = tokenStore
    }

    func searchApartments(query: String) async throws -> [Apartment] {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        let queryItems = trimmed.isEmpty ? [] : [URLQueryItem(name: "q", value: trimmed)]
        let dtos: [APIApartmentDTO] = try await apiClient.getAllPages("apartments/search", queryItems: queryItems)
        return dtos.map { $0.toModel() }
            .sorted {
                if $0.building != $1.building {
                    return $0.building < $1.building
                }
                return $0.number < $1.number
            }
    }

    func getApartment(id: UUID) async throws -> Apartment {
        let dto: APIApartmentDTO = try await apiClient.get("apartments/\(id.uuidString.lowercased())")
        return dto.toModel()
    }

    func getApartmentByUser(userId: UUID) async throws -> Apartment {
        if let persistedUser = tokenStore?.loadSession()?.user, persistedUser.id == userId {
            guard let apartmentId = persistedUser.apartmentId else {
                throw APIError.notFound("Nenhum apartamento vinculado a esta conta.")
            }
            return try await getApartment(id: apartmentId)
        }

        let me: APIUserDTO = try await apiClient.get("users/me")
        guard me.id == userId, let apartmentId = me.apartmentId else {
            throw APIError.notFound("Nenhum apartamento vinculado a esta conta.")
        }
        return try await getApartment(id: apartmentId)
    }

    func updateApartment(_ apartment: Apartment) async throws -> Apartment {
        let payload = APIUpdateApartmentRequest(
            number: apartment.number,
            building: apartment.building,
            floor: apartment.floor,
            parkingSpaces: apartment.parkingSpaces,
            storageUnit: apartment.storageUnit.trimmedNonEmpty
        )
        let dto: APIApartmentDTO = try await apiClient.patch(
            "apartments/\(apartment.id.uuidString.lowercased())",
            body: payload
        )
        return dto.toModel()
    }
}

// MARK: - Visitor Repository

final class APIVisitorRepository: VisitorRepositoryProtocol {
    private let apiClient: APIClientProtocol
    private let apartmentIdProvider: () -> UUID?
    private let roleProvider: () -> UserRole?

    init(
        apiClient: APIClientProtocol,
        apartmentIdProvider: @escaping () -> UUID? = { nil },
        roleProvider: @escaping () -> UserRole? = { nil }
    ) {
        self.apiClient = apiClient
        self.apartmentIdProvider = apartmentIdProvider
        self.roleProvider = roleProvider
    }

    func getVisitors() async throws -> [Visitor] {
        let dtos: [APIVisitorDTO] = try await apiClient.getAllPages("visitors")
        return try dtos.map { try $0.toModel() }
            .sorted { $0.arrivalDate > $1.arrivalDate }
    }

    func getVisitor(id: UUID) async throws -> Visitor {
        let dto: APIVisitorDTO = try await apiClient.get("visitors/\(id.uuidString.lowercased())")
        return try dto.toModel()
    }

    func createVisitor(_ visitor: Visitor) async throws -> Visitor {
        let apartmentId = try resolveStaffApartmentId(role: roleProvider(), apartmentId: apartmentIdProvider())
        let accessCode = visitor.accessCode.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
            ? Self.generateAccessCode()
            : visitor.accessCode.trimmingCharacters(in: .whitespacesAndNewlines)

        let payload = APICreateVisitorRequest(
            apartmentId: apartmentId,
            name: visitor.name.trimmingCharacters(in: .whitespacesAndNewlines),
            phone: visitor.phone.trimmingCharacters(in: .whitespacesAndNewlines),
            arrivalDate: APIDateCodec.formatDateTime(visitor.arrivalDate),
            expirationDate: APIDateCodec.formatDateTime(visitor.expirationDate),
            vehicle: visitor.vehicle.trimmedNonEmpty,
            accessCode: accessCode,
            visitorType: visitor.visitorType,
            notes: visitor.notes.trimmedNonEmpty
        )
        let dto: APIVisitorDTO = try await apiClient.post("visitors", body: payload)
        return try dto.toModel()
    }

    func updateVisitor(_ visitor: Visitor) async throws -> Visitor {
        let payload = APIUpdateVisitorRequest(
            name: visitor.name.trimmingCharacters(in: .whitespacesAndNewlines),
            phone: visitor.phone.trimmingCharacters(in: .whitespacesAndNewlines),
            arrivalDate: APIDateCodec.formatDateTime(visitor.arrivalDate),
            expirationDate: APIDateCodec.formatDateTime(visitor.expirationDate),
            vehicle: visitor.vehicle.trimmedNonEmpty,
            notes: visitor.notes.trimmedNonEmpty,
            status: visitor.status == .cancelled ? .cancelled : nil
        )
        let dto: APIVisitorDTO = try await apiClient.patch(
            "visitors/\(visitor.id.uuidString.lowercased())",
            body: payload
        )
        return try dto.toModel()
    }

    func cancelVisitor(id: UUID) async throws {
        let _: APIVisitorDTO = try await apiClient.patch(
            "visitors/\(id.uuidString.lowercased())",
            body: APICancelStatusRequest(status: VisitorStatus.cancelled)
        )
    }

    func getUpcomingVisitors() async throws -> [Visitor] {
        let now = Date()
        return try await getVisitors().filter { $0.arrivalDate >= now && $0.status != .cancelled }
    }

    func getVisitorHistory() async throws -> [Visitor] {
        let now = Date()
        return try await getVisitors().filter { $0.arrivalDate < now || $0.status == .cancelled }
    }

    private static func generateAccessCode() -> String {
        let letters = "ABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
        return String((0..<6).map { _ in letters.randomElement()! })
    }
}

// MARK: - Delivery Repository

final class APIDeliveryRepository: DeliveryRepositoryProtocol {
    private let apiClient: APIClientProtocol
    private let apartmentIdProvider: () -> UUID?
    private let recipientNameProvider: () -> String?
    private let roleProvider: () -> UserRole?

    init(
        apiClient: APIClientProtocol,
        apartmentIdProvider: @escaping () -> UUID? = { nil },
        recipientNameProvider: @escaping () -> String? = { nil },
        roleProvider: @escaping () -> UserRole? = { nil }
    ) {
        self.apiClient = apiClient
        self.apartmentIdProvider = apartmentIdProvider
        self.recipientNameProvider = recipientNameProvider
        self.roleProvider = roleProvider
    }

    func getDeliveries() async throws -> [Delivery] {
        let dtos: [APIDeliveryDTO] = try await apiClient.getAllPages("deliveries")
        return try dtos.map { try $0.toModel() }
            .sorted { $0.receivedAt > $1.receivedAt }
    }

    func getDelivery(id: UUID) async throws -> Delivery {
        let dto: APIDeliveryDTO = try await apiClient.get("deliveries/\(id.uuidString.lowercased())")
        return try dto.toModel()
    }

    func createDelivery(_ delivery: Delivery) async throws -> Delivery {
        let payload = APICreateDeliveryRequest(
            apartmentId: apartmentIdProvider()?.uuidString.lowercased(),
            company: delivery.company,
            trackingNumber: delivery.trackingNumber,
            receivedAt: APIDateCodec.formatDateTime(delivery.receivedAt),
            pickupAt: delivery.pickupAt.map { APIDateCodec.formatDateTime($0) },
            status: delivery.status,
            recipientName: recipientNameProvider() ?? "Morador",
            packageType: "Encomenda",
            notes: nil
        )
        let dto: APIDeliveryDTO = try await apiClient.post("deliveries", body: payload)
        return try dto.toModel()
    }

    func markAsPickedUp(id: UUID) async throws -> Delivery {
        if roleProvider() == .resident {
            throw APIError.forbidden("Apenas a portaria ou administração pode confirmar a retirada de encomendas.")
        }
        let payload = APIUpdateDeliveryRequest(
            status: .pickedUp,
            pickupAt: APIDateCodec.formatDateTime(Date())
        )
        let dto: APIDeliveryDTO = try await apiClient.patch(
            "deliveries/\(id.uuidString.lowercased())",
            body: payload
        )
        return try dto.toModel()
    }

    func getRecentDeliveries() async throws -> [Delivery] {
        let deliveries = try await getDeliveries()
        let weekAgo = Calendar.current.date(byAdding: .day, value: -7, to: Date())!
        return deliveries.filter { $0.receivedAt >= weekAgo }
    }
}

// MARK: - Payment Repository

final class APIPaymentRepository: PaymentRepositoryProtocol {
    private let apiClient: APIClientProtocol
    private let apartmentIdProvider: () -> UUID?
    private let roleProvider: () -> UserRole?

    init(
        apiClient: APIClientProtocol,
        apartmentIdProvider: @escaping () -> UUID? = { nil },
        roleProvider: @escaping () -> UserRole? = { nil }
    ) {
        self.apiClient = apiClient
        self.apartmentIdProvider = apartmentIdProvider
        self.roleProvider = roleProvider
    }

    func getPayments() async throws -> [Payment] {
        let dtos: [APIPaymentDTO] = try await apiClient.getAllPages("payments")
        return try dtos.map { try $0.toModel() }
            .sorted { $0.dueDate > $1.dueDate }
    }

    func getPayment(id: UUID) async throws -> Payment {
        let dto: APIPaymentDTO = try await apiClient.get("payments/\(id.uuidString.lowercased())")
        return try dto.toModel()
    }

    func createPayment(_ payment: Payment) async throws -> Payment {
        let payload = APICreatePaymentRequest(
            apartmentId: apartmentIdProvider()?.uuidString.lowercased(),
            referenceMonth: payment.referenceMonth,
            amount: payment.amount,
            dueDate: APIDateCodec.formatDateTime(payment.dueDate),
            paidDate: payment.paidDate.map { APIDateCodec.formatDateTime($0) },
            status: payment.status,
            paymentMethod: payment.paymentMethod
        )
        let dto: APIPaymentDTO = try await apiClient.post("payments", body: payload)
        return try dto.toModel()
    }

    func processPayment(id: UUID, method: PaymentMethod) async throws -> Payment {
        if roleProvider() == .resident {
            throw APIError.forbidden("Moradores não podem marcar pagamentos como pagos; utilize o fluxo do provedor.")
        }
        let payload = APIUpdatePaymentRequest(
            status: .paid,
            paidDate: APIDateCodec.formatDateTime(Date()),
            paymentMethod: method
        )
        let dto: APIPaymentDTO = try await apiClient.patch(
            "payments/\(id.uuidString.lowercased())",
            body: payload
        )
        return try dto.toModel()
    }

    func getOutstandingBalance() async throws -> Double {
        let payments = try await getPayments()
        return payments
            .filter { $0.status == .pending || $0.status == .overdue }
            .reduce(0) { $0 + $1.amount }
    }

    func getPaymentHistory() async throws -> [Payment] {
        let payments = try await getPayments()
        return payments
            .filter { $0.status == .paid }
            .sorted { ($0.paidDate ?? .distantPast) > ($1.paidDate ?? .distantPast) }
    }
}

// MARK: - Reservation Repository

final class APIReservationRepository: ReservationRepositoryProtocol {
    private let apiClient: APIClientProtocol
    private let now: () -> Date
    private let apartmentIdProvider: () -> UUID?
    private let roleProvider: () -> UserRole?
    private let resolveTimeZone: () async -> TimeZone

    init(
        apiClient: APIClientProtocol,
        now: @escaping () -> Date = Date.init,
        apartmentIdProvider: @escaping () -> UUID? = { nil },
        roleProvider: @escaping () -> UserRole? = { nil },
        resolveTimeZone: @escaping () async -> TimeZone = { .current }
    ) {
        self.apiClient = apiClient
        self.now = now
        self.apartmentIdProvider = apartmentIdProvider
        self.roleProvider = roleProvider
        self.resolveTimeZone = resolveTimeZone
    }

    func facilityTimeZone() async -> TimeZone {
        await resolveTimeZone()
    }

    func getReservations() async throws -> [Reservation] {
        try await getReservations(timeZone: await facilityTimeZone())
    }

    private func getReservations(timeZone: TimeZone) async throws -> [Reservation] {
        let dtos: [APIReservationDTO] = try await apiClient.getAllPages("reservations")
        return try dtos.map { try $0.toModel(timeZone: timeZone) }
            .sorted { $0.date > $1.date }
    }

    func getReservation(id: UUID) async throws -> Reservation {
        let timeZone = await facilityTimeZone()
        let dto: APIReservationDTO = try await apiClient.get("reservations/\(id.uuidString.lowercased())")
        return try dto.toModel(timeZone: timeZone)
    }

    func createReservation(_ reservation: Reservation) async throws -> Reservation {
        let apartmentId = try resolveStaffApartmentId(role: roleProvider(), apartmentId: apartmentIdProvider())
        let timeZone = if let formTimeZone = reservation.facilityTimeZone {
            formTimeZone
        } else {
            await facilityTimeZone()
        }
        guard try await checkAvailability(
            area: reservation.area,
            date: reservation.date,
            startTime: reservation.startTime,
            endTime: reservation.endTime,
            timeZone: timeZone
        ) else {
            throw APIError.conflict("O horário selecionado não está disponível.")
        }

        let payload = APICreateReservationRequest(
            apartmentId: apartmentId,
            area: reservation.area,
            date: APIDateCodec.formatDateOnly(reservation.date, timeZone: timeZone),
            startTime: reservation.startTime,
            endTime: reservation.endTime,
            numberOfPeople: 1,
            notes: nil
        )
        let dto: APIReservationDTO = try await apiClient.post("reservations", body: payload)
        return try dto.toModel(timeZone: timeZone)
    }

    func cancelReservation(id: UUID) async throws {
        let _: APIReservationDTO = try await apiClient.patch(
            "reservations/\(id.uuidString.lowercased())",
            body: APICancelStatusRequest(status: ReservationStatus.cancelled)
        )
    }

    func getUpcomingReservations() async throws -> [Reservation] {
        let reservations = try await getReservations()
        return ReservationSchedule.upcoming(reservations, asOf: now())
    }

    func getBookedSlots(area: ReservationArea, date: Date) async throws -> [ReservationBookedSlot] {
        try await getBookedSlots(area: area, date: date, timeZone: await facilityTimeZone())
    }

    private func getBookedSlots(area: ReservationArea, date: Date, timeZone: TimeZone) async throws -> [ReservationBookedSlot] {
        let query = [
            URLQueryItem(name: "area", value: area.rawValue),
            URLQueryItem(name: "date", value: APIDateCodec.formatDateOnly(date, timeZone: timeZone))
        ]
        do {
            let response: APIReservationAvailabilityResponse = try await apiClient.get(
                "reservations/availability",
                queryItems: query
            )
            return response.slots
                .map { $0.toModel() }
                .sorted { $0.startTime < $1.startTime }
        } catch let apiError as APIError {
            if case .notFound = apiError {
                return try await fallbackBookedSlotsFromReservations(area: area, date: date, timeZone: timeZone)
            }
            if case .httpError(let code, _) = apiError, code == 405 || code == 501 {
                return try await fallbackBookedSlotsFromReservations(area: area, date: date, timeZone: timeZone)
            }
            throw apiError
        }
    }

    private func fallbackBookedSlotsFromReservations(
        area: ReservationArea, date: Date, timeZone: TimeZone
    ) async throws -> [ReservationBookedSlot] {
        let reservations = try await getReservations(timeZone: timeZone)
        let calendar = ReservationSchedule.calendar(in: timeZone)
        return reservations
            .filter { reservation in
                reservation.area == area &&
                calendar.isDate(reservation.date, inSameDayAs: date) &&
                (reservation.status == .confirmed || reservation.status == .pending)
            }
            .map { ReservationBookedSlot(startTime: $0.startTime, endTime: $0.endTime) }
            .sorted { $0.startTime < $1.startTime }
    }

    func checkAvailability(area: ReservationArea, date: Date, startTime: String, endTime: String) async throws -> Bool {
        try await checkAvailability(
            area: area, date: date, startTime: startTime, endTime: endTime, timeZone: await facilityTimeZone()
        )
    }

    private func checkAvailability(
        area: ReservationArea, date: Date, startTime: String, endTime: String, timeZone: TimeZone
    ) async throws -> Bool {
        let calendar = ReservationSchedule.calendar(in: timeZone)
        guard isValidTimeRange(startTime: startTime, endTime: endTime),
              isWithinOpeningHours(area: area, startTime: startTime, endTime: endTime),
              let start = ReservationSchedule.date(on: date, time: startTime, calendar: calendar),
              start >= now() else {
            return false
        }

        let bookedSlots = try await getBookedSlots(area: area, date: date, timeZone: timeZone)
        let conflicting = bookedSlots.filter { slot in
            isTimeOverlapping(start1: startTime, end1: endTime, start2: slot.startTime, end2: slot.endTime)
        }
        return conflicting.isEmpty
    }

    private func isTimeOverlapping(start1: String, end1: String, start2: String, end2: String) -> Bool {
        guard let t1 = ReservationSchedule.minutesSinceMidnight(start1),
              let t2 = ReservationSchedule.minutesSinceMidnight(end1),
              let t3 = ReservationSchedule.minutesSinceMidnight(start2),
              let t4 = ReservationSchedule.minutesSinceMidnight(end2) else {
            return false
        }
        return t1 < t4 && t3 < t2
    }

    private func isValidTimeRange(startTime: String, endTime: String) -> Bool {
        guard let start = ReservationSchedule.minutesSinceMidnight(startTime),
              let end = ReservationSchedule.minutesSinceMidnight(endTime) else {
            return false
        }
        return start < end
    }

    private func isWithinOpeningHours(area: ReservationArea, startTime: String, endTime: String) -> Bool {
        let openingTimes = area.openingHours
            .split(separator: "-")
            .map { $0.trimmingCharacters(in: .whitespaces) }
        guard openingTimes.count == 2,
              let opening = ReservationSchedule.minutesSinceMidnight(openingTimes[0]),
              let closing = ReservationSchedule.minutesSinceMidnight(openingTimes[1]),
              let start = ReservationSchedule.minutesSinceMidnight(startTime),
              let end = ReservationSchedule.minutesSinceMidnight(endTime) else {
            return false
        }
        return start >= opening && end <= closing
    }
}

// MARK: - Maintenance Repository

final class APIMaintenanceRepository: MaintenanceRepositoryProtocol {
    private let apiClient: APIClientProtocol
    private let apartmentIdProvider: () -> UUID?
    private let roleProvider: () -> UserRole?

    init(
        apiClient: APIClientProtocol,
        apartmentIdProvider: @escaping () -> UUID? = { nil },
        roleProvider: @escaping () -> UserRole? = { nil }
    ) {
        self.apiClient = apiClient
        self.apartmentIdProvider = apartmentIdProvider
        self.roleProvider = roleProvider
    }

    func getMaintenanceRequests() async throws -> [MaintenanceRequest] {
        let dtos: [APIMaintenanceRequestDTO] = try await apiClient.getAllPages("maintenance")
        return try dtos.map { try $0.toModel() }
            .sorted { $0.createdAt > $1.createdAt }
    }

    func getMaintenanceRequest(id: UUID) async throws -> MaintenanceRequest {
        let dto: APIMaintenanceRequestDTO = try await apiClient.get("maintenance/\(id.uuidString.lowercased())")
        return try dto.toModel()
    }

    func createMaintenanceRequest(_ request: MaintenanceRequest) async throws -> MaintenanceRequest {
        let apartmentId = try resolveStaffApartmentId(role: roleProvider(), apartmentId: apartmentIdProvider())
        let payload = APICreateMaintenanceRequest(
            apartmentId: apartmentId,
            category: request.category,
            title: request.title.trimmingCharacters(in: .whitespacesAndNewlines),
            requestDescription: request.requestDescription.trimmingCharacters(in: .whitespacesAndNewlines),
            priority: request.priority,
            photos: request.photos
        )
        let dto: APIMaintenanceRequestDTO = try await apiClient.post("maintenance", body: payload)
        return try dto.toModel()
    }

    func updateMaintenanceRequest(_ request: MaintenanceRequest) async throws -> MaintenanceRequest {
        let payload = APIUpdateMaintenanceRequest(
            title: request.title.trimmingCharacters(in: .whitespacesAndNewlines),
            requestDescription: request.requestDescription.trimmingCharacters(in: .whitespacesAndNewlines),
            photos: request.photos,
            status: request.status == .cancelled ? .cancelled : nil
        )
        let dto: APIMaintenanceRequestDTO = try await apiClient.patch(
            "maintenance/\(request.id.uuidString.lowercased())",
            body: payload
        )
        return try dto.toModel()
    }

    func cancelMaintenanceRequest(id: UUID) async throws {
        let _: APIMaintenanceRequestDTO = try await apiClient.patch(
            "maintenance/\(id.uuidString.lowercased())",
            body: APICancelStatusRequest(status: MaintenanceStatus.cancelled)
        )
    }

    func getActiveRequests() async throws -> [MaintenanceRequest] {
        let requests = try await getMaintenanceRequests()
        return requests.filter { $0.status != .completed && $0.status != .cancelled }
    }
}

// MARK: - Announcement Repository

final class APIAnnouncementRepository: AnnouncementRepositoryProtocol {
    private let apiClient: APIClientProtocol

    init(apiClient: APIClientProtocol) {
        self.apiClient = apiClient
    }

    func getAnnouncements() async throws -> [Announcement] {
        let dtos: [APIAnnouncementDTO] = try await apiClient.getAllPages("announcements")
        return try dtos.map { try $0.toModel() }
            .sorted { $0.createdAt > $1.createdAt }
    }

    func getAnnouncement(id: UUID) async throws -> Announcement {
        let dto: APIAnnouncementDTO = try await apiClient.get("announcements/\(id.uuidString.lowercased())")
        return try dto.toModel()
    }

    func markAsRead(id: UUID) async throws {
        try await apiClient.putEmpty("announcements/\(id.uuidString.lowercased())/read")
    }

    func getUnreadAnnouncements() async throws -> [Announcement] {
        try await getAnnouncements().filter { !$0.isRead }
    }
}

// MARK: - Document Repository

final class APIDocumentRepository: DocumentRepositoryProtocol {
    private let apiClient: APIClientProtocol

    init(apiClient: APIClientProtocol) {
        self.apiClient = apiClient
    }

    func getDocuments() async throws -> [Document] {
        let dtos: [APIDocumentDTO] = try await apiClient.getAllPages("documents")
        return try dtos.map { try $0.toModel() }
            .sorted { $0.date > $1.date }
    }

    func getDocument(id: UUID) async throws -> Document {
        let dto: APIDocumentDTO = try await apiClient.get("documents/\(id.uuidString.lowercased())")
        return try dto.toModel()
    }

    func getDocumentsByCategory(_ category: DocumentCategory) async throws -> [Document] {
        try await getDocuments().filter { $0.category == category }
    }

    func searchDocuments(query: String) async throws -> [Document] {
        let lowercasedQuery = query.lowercased()
        return try await getDocuments().filter { document in
            document.title.lowercased().contains(lowercasedQuery) ||
            document.category.displayName.lowercased().contains(lowercasedQuery)
        }
    }
}

// MARK: - Notification Repository

final class APINotificationRepository: NotificationRepositoryProtocol {
    private let apiClient: APIClientProtocol

    init(apiClient: APIClientProtocol) {
        self.apiClient = apiClient
    }

    func getNotifications() async throws -> [AppNotification] {
        let dtos: [APINotificationDTO] = try await apiClient.getAllPages("notifications")
        return try dtos.map { try $0.toModel() }
            .sorted { $0.date > $1.date }
    }

    func getNotification(id: UUID) async throws -> AppNotification {
        let dto: APINotificationDTO = try await apiClient.get("notifications/\(id.uuidString.lowercased())")
        return try dto.toModel()
    }

    func markAsRead(id: UUID) async throws {
        let _: APINotificationDTO = try await apiClient.patch(
            "notifications/\(id.uuidString.lowercased())",
            body: APIUpdateNotificationRequest(isRead: true)
        )
    }

    func markAllAsRead() async throws {
        let unread = try await getUnreadNotifications()
        for notification in unread {
            try await markAsRead(id: notification.id)
        }
    }

    func getUnreadCount() async throws -> Int {
        try await getUnreadNotifications().count
    }

    func getUnreadNotifications() async throws -> [AppNotification] {
        try await getNotifications().filter { !$0.isRead }
    }
}

// MARK: - Community Repository

final class APICommunityRepository: CommunityRepositoryProtocol {
    private let apiClient: APIClientProtocol
    private let apartmentIdProvider: () -> UUID?
    private let roleProvider: () -> UserRole?

    init(
        apiClient: APIClientProtocol,
        apartmentIdProvider: @escaping () -> UUID? = { nil },
        roleProvider: @escaping () -> UserRole? = { nil }
    ) {
        self.apiClient = apiClient
        self.apartmentIdProvider = apartmentIdProvider
        self.roleProvider = roleProvider
    }

    func getPosts() async throws -> [CommunityPost] {
        let dtos: [APICommunityPostDTO] = try await apiClient.getAllPages("community-posts")
        return try dtos.map { try $0.toModel() }
            .sorted { $0.createdAt > $1.createdAt }
    }

    func getPost(id: UUID) async throws -> CommunityPost {
        let dto: APICommunityPostDTO = try await apiClient.get("community-posts/\(id.uuidString.lowercased())")
        return try dto.toModel()
    }

    func createPost(_ post: CommunityPost) async throws -> CommunityPost {
        let apartmentId = try resolveStaffApartmentId(role: roleProvider(), apartmentId: apartmentIdProvider())
        let payload = APICreateCommunityPostRequest(
            apartmentId: apartmentId,
            title: post.title.trimmingCharacters(in: .whitespacesAndNewlines),
            body: post.body.trimmingCharacters(in: .whitespacesAndNewlines),
            category: post.category,
            imageUrl: post.imageUrl.trimmedNonEmpty
        )
        let dto: APICommunityPostDTO = try await apiClient.post("community-posts", body: payload)
        return try dto.toModel()
    }

    func reportPost(id: UUID) async throws {
        let _: APICommunityPostDTO = try await apiClient.patch(
            "community-posts/\(id.uuidString.lowercased())",
            body: APIReportCommunityPostRequest(isReported: true)
        )
    }

    func getPostsByCategory(_ category: CommunityCategory) async throws -> [CommunityPost] {
        try await getPosts().filter { $0.category == category }
    }
}

private func resolveStaffApartmentId(role: UserRole?, apartmentId: UUID?) throws -> String? {
    guard role == .staff || role == .administrator else {
        return nil
    }
    guard let apartmentId else {
        throw APIError.validationError("Selecione um apartamento para continuar.")
    }
    return apartmentId.uuidString.lowercased()
}
