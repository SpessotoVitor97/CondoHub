//
//  APIRepositoriesTests.swift
//  CondoHubTests
//

import Foundation
import Testing
@testable import CondoHub

struct APIRepositoriesTests {
    private static let apartmentID = UUID(uuidString: "11111111-1111-1111-1111-111111111111")!
    private static let userID = UUID(uuidString: "22222222-2222-2222-2222-222222222222")!
    private static let recordID = UUID(uuidString: "33333333-3333-3333-3333-333333333333")!

    private func makeClient(
        handler: @escaping MockURLProtocol.Handler
    ) -> (URLSessionAPIClient, String) {
        let id = UUID().uuidString
        let session = MockURLProtocol.makeSession(id: id, handler: handler)
        let client = URLSessionAPIClient(
            configuration: APIConfiguration(baseURL: URL(string: "http://localhost:8080")!),
            session: session,
            tokenProvider: { "test-jwt" }
        )
        return (client, id)
    }

    private func jsonResponse(_ request: URLRequest, status: Int = 200, object: Any) throws -> (HTTPURLResponse, Data) {
        let response = HTTPURLResponse(
            url: request.url!,
            statusCode: status,
            httpVersion: nil,
            headerFields: ["Content-Type": "application/json"]
        )!
        let data = try JSONSerialization.data(withJSONObject: object)
        return (response, data)
    }

    @Test func apartmentRepositoryDecodesNestedChildren() async throws {
        let (client, id) = makeClient { request in
            if request.url?.path == "/api/v1/users/me" {
                return try self.jsonResponse(request, object: [
                    "id": Self.userID.uuidString.lowercased(),
                    "name": "Resident Demo",
                    "email": "resident@condohub.example",
                    "phone": "11999999999",
                    "role": "resident",
                    "apartmentId": Self.apartmentID.uuidString.lowercased(),
                    "isVerified": true,
                    "isFaceIDEnabled": false
                ])
            }
            #expect(request.url?.path == "/api/v1/apartments/\(Self.apartmentID.uuidString.lowercased())")
            return try self.jsonResponse(request, object: [
                "id": Self.apartmentID.uuidString.lowercased(),
                "number": "304",
                "building": "Torre A",
                "floor": 3,
                "parkingSpaces": ["G1-12"],
                "storageUnit": "D-04",
                "householdMembers": [[
                    "id": Self.recordID.uuidString.lowercased(),
                    "name": "Maria Silva",
                    "relationship": "Cônjuge",
                    "apartmentId": Self.apartmentID.uuidString.lowercased()
                ]],
                "pets": [[
                    "id": Self.recordID.uuidString.lowercased(),
                    "name": "Thor",
                    "species": "Cachorro",
                    "apartmentId": Self.apartmentID.uuidString.lowercased()
                ]],
                "vehicles": [[
                    "id": Self.recordID.uuidString.lowercased(),
                    "licensePlate": "ABC-1234",
                    "model": "Honda Civic",
                    "color": "Prata",
                    "parkingSpace": "G1-12",
                    "apartmentId": Self.apartmentID.uuidString.lowercased()
                ]]
            ])
        }
        defer { MockURLProtocol.unregister(id: id) }

        let repo = APIApartmentRepository(apiClient: client)
        let apartment = try await repo.getApartmentByUser(userId: Self.userID)
        #expect(apartment.number == "304")
        #expect(apartment.building == "Torre A")
        #expect(apartment.householdMembers?.count == 1)
        #expect(apartment.pets?.first?.name == "Thor")
        #expect(apartment.vehicles?.first?.licensePlate == "ABC-1234")
    }

    @Test func apartmentRepositoryThrowsNotFoundForStaffWithoutAssignedApartment() async throws {
        let tokenStore = InMemoryTokenStore()
        let staffUser = User(
            id: Self.userID,
            name: "Porteiro",
            email: "staff@condohub.example",
            phone: "11999999999",
            role: .staff,
            apartmentId: nil
        )
        tokenStore.saveSession(PersistedAuthSession(
            accessToken: "staff-token",
            expiresAt: Date().addingTimeInterval(3600),
            user: PersistedUser(from: staffUser)
        ))

        let (client, id) = makeClient { request in
            Issue.record("Should not fetch apartments for staff without an assigned apartment: \(request.url?.path ?? "")")
            return try self.jsonResponse(request, object: [])
        }
        defer { MockURLProtocol.unregister(id: id) }

        let repo = APIApartmentRepository(apiClient: client, tokenStore: tokenStore)
        await #expect(throws: APIError.self) {
            _ = try await repo.getApartmentByUser(userId: Self.userID)
        }
    }

    @Test func visitorRepositorySendsResidentAllowedFieldsAndCancels() async throws {
        let (client, id) = makeClient { request in
            let body = MockURLProtocol.bodyData(from: request)
                .flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] } ?? [:]

            if request.httpMethod == "POST" {
                #expect(request.url?.path == "/api/v1/visitors")
                #expect(body["apartmentId"] == nil)
                #expect(body["status"] == nil)
                #expect((body["accessCode"] as? String)?.isEmpty == false)
                return try self.jsonResponse(request, status: 201, object: [
                    "id": Self.recordID.uuidString.lowercased(),
                    "name": body["name"] as? String ?? "",
                    "phone": body["phone"] as? String ?? "",
                    "arrivalDate": body["arrivalDate"] as? String ?? "",
                    "expirationDate": body["expirationDate"] as? String ?? "",
                    "accessCode": body["accessCode"] as? String ?? "ABC123",
                    "status": "pending",
                    "visitorType": "guest"
                ])
            } else {
                #expect(request.httpMethod == "PATCH")
                #expect(request.url?.path == "/api/v1/visitors/\(Self.recordID.uuidString.lowercased())")
                #expect(body["status"] as? String == "cancelled")
                return try self.jsonResponse(request, object: [
                    "id": Self.recordID.uuidString.lowercased(),
                    "name": "Ana",
                    "phone": "11999999999",
                    "arrivalDate": "2026-12-22T10:00:00.000Z",
                    "expirationDate": "2026-12-22T18:00:00.000Z",
                    "accessCode": "ABC123",
                    "status": "cancelled",
                    "visitorType": "guest"
                ])
            }
        }
        defer { MockURLProtocol.unregister(id: id) }

        let repo = APIVisitorRepository(apiClient: client)
        let created = try await repo.createVisitor(Visitor(
            name: "Ana",
            phone: "11999999999",
            arrivalDate: Date(),
            expirationDate: Date().addingTimeInterval(3600),
            accessCode: ""
        ))
        #expect(created.id == Self.recordID)
        #expect(!created.accessCode.isEmpty)

        try await repo.cancelVisitor(id: Self.recordID)
    }

    @Test func reservationRepositoryPreservesAllEnumsAndCreatesWithDateOnly() async throws {
        let futureDate = Calendar.current.date(byAdding: .day, value: 3, to: Date())!
        let futureDateStr = APIDateCodec.formatDateOnly(futureDate)

        let (client, id) = makeClient { request in
            if request.httpMethod == "GET" {
                return try self.jsonResponse(request, object: [[
                    "id": Self.recordID.uuidString.lowercased(),
                    "area": "bbq_area",
                    "date": futureDateStr,
                    "startTime": "12:00",
                    "endTime": "15:00",
                    "status": "confirmed",
                    "reservationCode": "RES-001",
                    "fee": 100.0,
                    "numberOfPeople": 10,
                    "residentName": "Vitor"
                ]])
            }
            if request.httpMethod == "POST" {
                let body = MockURLProtocol.bodyData(from: request)
                    .flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] } ?? [:]
                #expect(body["apartmentId"] == nil)
                #expect(body["date"] as? String == futureDateStr)
                #expect(body["area"] as? String == "coworking")
                return try self.jsonResponse(request, status: 201, object: [
                    "id": UUID().uuidString.lowercased(),
                    "area": "coworking",
                    "date": futureDateStr,
                    "startTime": "10:00",
                    "endTime": "12:00",
                    "status": "pending",
                    "reservationCode": "RES-002",
                    "fee": 0.0
                ])
            }
            let body = MockURLProtocol.bodyData(from: request)
                .flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] } ?? [:]
            #expect(body["status"] as? String == "cancelled")
            return try self.jsonResponse(request, object: [
                "id": Self.recordID.uuidString.lowercased(),
                "area": "bbq_area",
                "date": futureDateStr,
                "startTime": "12:00",
                "endTime": "15:00",
                "status": "cancelled",
                "reservationCode": "RES-001",
                "fee": 100.0
            ])
        }
        defer { MockURLProtocol.unregister(id: id) }

        let repo = APIReservationRepository(apiClient: client)
        let list = try await repo.getReservations()
        #expect(list.first?.area == .bbqArea)

        let conflict = try await repo.checkAvailability(area: .bbqArea, date: futureDate, startTime: "13:00", endTime: "16:00")
        #expect(conflict == false)

        let created = try await repo.createReservation(Reservation(
            area: .coworking,
            date: futureDate,
            startTime: "10:00",
            endTime: "12:00"
        ))
        #expect(created.area == .coworking)
        #expect(created.reservationCode == "RES-002")

        try await repo.cancelReservation(id: Self.recordID)
    }

    @Test func deliveriesPaymentsMaintenanceAnnouncementsDocumentsNotificationsAndCommunity() async throws {
        let (client, id) = makeClient { request in
            let path = request.url?.path ?? ""
            let method = request.httpMethod ?? "GET"

            if path == "/api/v1/deliveries" {
                return try self.jsonResponse(request, object: [[
                    "id": Self.recordID.uuidString.lowercased(),
                    "company": "Mercado Livre",
                    "trackingNumber": "ML123",
                    "receivedAt": "2026-12-20T12:00:00.000Z",
                    "status": "ready_for_pickup"
                ]])
            }
            if path.hasPrefix("/api/v1/deliveries/"), method == "PATCH" {
                return try self.jsonResponse(request, object: [
                    "id": Self.recordID.uuidString.lowercased(),
                    "company": "Mercado Livre",
                    "trackingNumber": "ML123",
                    "receivedAt": "2026-12-20T12:00:00.000Z",
                    "pickupAt": "2026-12-21T12:00:00.000Z",
                    "status": "picked_up"
                ])
            }
            if path == "/api/v1/payments" {
                return try self.jsonResponse(request, object: [[
                    "id": Self.recordID.uuidString.lowercased(),
                    "referenceMonth": "Dezembro 2026",
                    "amount": 950.5,
                    "dueDate": "2026-12-30T00:00:00.000Z",
                    "status": "pending"
                ]])
            }
            if path.hasPrefix("/api/v1/payments/"), method == "PATCH" {
                return try self.jsonResponse(request, object: [
                    "id": Self.recordID.uuidString.lowercased(),
                    "referenceMonth": "Dezembro 2026",
                    "amount": 950.5,
                    "dueDate": "2026-12-30T00:00:00.000Z",
                    "paidDate": "2026-12-21T12:00:00.000Z",
                    "status": "paid",
                    "paymentMethod": "pix"
                ])
            }
            if path == "/api/v1/maintenance", method == "POST" {
                let body = MockURLProtocol.bodyData(from: request)
                    .flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] } ?? [:]
                #expect(body["apartmentId"] == nil)
                #expect(body["category"] as? String == "air_conditioning")
                return try self.jsonResponse(request, status: 201, object: [
                    "id": Self.recordID.uuidString.lowercased(),
                    "category": "air_conditioning",
                    "title": "AC barulhento",
                    "requestDescription": "Fazendo ruído forte",
                    "priority": "high",
                    "createdAt": "2026-12-21T10:00:00.000Z",
                    "status": "under_review",
                    "photos": []
                ])
            }
            if path == "/api/v1/announcements/\(Self.recordID.uuidString.lowercased())/read", method == "PUT" {
                let response = HTTPURLResponse(url: request.url!, statusCode: 204, httpVersion: nil, headerFields: nil)!
                return (response, Data())
            }
            if path == "/api/v1/documents" {
                return try self.jsonResponse(request, object: [[
                    "id": Self.recordID.uuidString.lowercased(),
                    "title": "Regimento Interno",
                    "category": "rules",
                    "date": "2026-12-01T00:00:00.000Z",
                    "fileType": "PDF",
                    "fileSize": 102400
                ]])
            }
            if path == "/api/v1/notifications" {
                return try self.jsonResponse(request, object: [[
                    "id": Self.recordID.uuidString.lowercased(),
                    "title": "Encomenda chegou",
                    "body": "Retirar na portaria",
                    "date": "2026-12-21T09:00:00.000Z",
                    "type": "delivery",
                    "isRead": false
                ]])
            }
            if path.hasPrefix("/api/v1/notifications/"), method == "PATCH" {
                return try self.jsonResponse(request, object: [
                    "id": Self.recordID.uuidString.lowercased(),
                    "title": "Encomenda chegou",
                    "body": "Retirar na portaria",
                    "date": "2026-12-21T09:00:00.000Z",
                    "type": "delivery",
                    "isRead": true
                ])
            }
            if path == "/api/v1/community-posts", method == "POST" {
                let body = MockURLProtocol.bodyData(from: request)
                    .flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] } ?? [:]
                #expect(body["apartmentId"] == nil)
                return try self.jsonResponse(request, status: 201, object: [
                    "id": Self.recordID.uuidString.lowercased(),
                    "title": "Vendo bicicleta",
                    "body": "Pouco usada",
                    "category": "for_sale",
                    "authorName": "Vitor",
                    "authorApartment": "304",
                    "createdAt": "2026-12-21T10:00:00.000Z",
                    "isReported": false
                ])
            }
            if path.hasPrefix("/api/v1/community-posts/"), method == "PATCH" {
                return try self.jsonResponse(request, object: [
                    "id": Self.recordID.uuidString.lowercased(),
                    "title": "Vendo bicicleta",
                    "body": "Pouco usada",
                    "category": "for_sale",
                    "authorName": "Vitor",
                    "authorApartment": "304",
                    "createdAt": "2026-12-21T10:00:00.000Z",
                    "isReported": true
                ])
            }
            return try self.jsonResponse(request, status: 404, object: ["error": "Not found"])
        }
        defer { MockURLProtocol.unregister(id: id) }

        let deliveryRepo = APIDeliveryRepository(apiClient: client)
        let deliveries = try await deliveryRepo.getDeliveries()
        #expect(deliveries.first?.status == .readyForPickup)
        let picked = try await deliveryRepo.markAsPickedUp(id: Self.recordID)
        #expect(picked.status == .pickedUp)

        let paymentRepo = APIPaymentRepository(apiClient: client)
        #expect(try await paymentRepo.getOutstandingBalance() == 950.5)
        let paid = try await paymentRepo.processPayment(id: Self.recordID, method: .pix)
        #expect(paid.status == .paid)
        #expect(paid.paymentMethod == .pix)

        let maintenanceRepo = APIMaintenanceRepository(apiClient: client)
        let createdMaint = try await maintenanceRepo.createMaintenanceRequest(MaintenanceRequest(
            category: .airConditioning,
            title: "AC barulhento",
            requestDescription: "Fazendo ruído forte",
            priority: .high
        ))
        #expect(createdMaint.category == .airConditioning)
        #expect(createdMaint.status == .underReview)

        let announcementRepo = APIAnnouncementRepository(apiClient: client)
        try await announcementRepo.markAsRead(id: Self.recordID)

        let documentRepo = APIDocumentRepository(apiClient: client)
        let docs = try await documentRepo.searchDocuments(query: "regimento")
        #expect(docs.count == 1)

        let notificationRepo = APINotificationRepository(apiClient: client)
        #expect(try await notificationRepo.getUnreadCount() == 1)
        try await notificationRepo.markAllAsRead()

        let communityRepo = APICommunityRepository(apiClient: client)
        let post = try await communityRepo.createPost(CommunityPost(
            title: "Vendo bicicleta",
            body: "Pouco usada",
            category: .forSale,
            authorName: "Vitor",
            authorApartment: "304"
        ))
        #expect(post.category == .forSale)
        try await communityRepo.reportPost(id: Self.recordID)
    }

    @Test func paymentRepositoryPaginatesAllPagesForListAndBalance() async throws {
        let (client, id) = makeClient { request in
            let components = URLComponents(url: request.url!, resolvingAgainstBaseURL: false)
            let offset = Int(components?.queryItems?.first { $0.name == "offset" }?.value ?? "0") ?? 0
            if offset == 0 {
                let page1: [[String: Any]] = (0..<100).map { index in
                    [
                        "id": UUID().uuidString.lowercased(),
                        "apartmentId": Self.apartmentID.uuidString.lowercased(),
                        "title": "Taxa \(index)",
                        "amount": 100.0,
                        "dueDate": "2026-12-01T00:00:00.000Z",
                        "paidDate": "2026-12-01T00:00:00.000Z",
                        "status": "paid",
                        "category": "condo_fee",
                        "paymentMethod": "pix",
                        "referenceMonth": "2026-12"
                    ]
                }
                return try self.jsonResponse(request, object: page1)
            }
            let page2: [[String: Any]] = [[
                "id": UUID().uuidString.lowercased(),
                "apartmentId": Self.apartmentID.uuidString.lowercased(),
                "title": "Taxa página 2",
                "amount": 250.0,
                "dueDate": "2027-01-10T00:00:00.000Z",
                "status": "pending",
                "category": "condo_fee",
                "referenceMonth": "2027-01"
            ]]
            return try self.jsonResponse(request, object: page2)
        }
        defer { MockURLProtocol.unregister(id: id) }

        let repo = APIPaymentRepository(apiClient: client)
        let payments = try await repo.getPayments()
        #expect(payments.count == 101)
        #expect(try await repo.getOutstandingBalance() == 250.0)
    }

    @Test func residentCannotMarkPaymentAsPaid() async throws {
        let (client, id) = makeClient { request in
            Issue.record("Resident payment mark-paid should not hit network: \(request.url?.path ?? "")")
            return try self.jsonResponse(request, object: [:])
        }
        defer { MockURLProtocol.unregister(id: id) }

        let repo = APIPaymentRepository(apiClient: client, roleProvider: { .resident })
        await #expect(throws: APIError.self) {
            _ = try await repo.processPayment(id: Self.recordID, method: .pix)
        }
    }

    @Test func residentCannotMarkDeliveryPickedUp() async throws {
        let (client, id) = makeClient { request in
            Issue.record("Resident delivery pickup should not hit network: \(request.url?.path ?? "")")
            return try self.jsonResponse(request, object: [:])
        }
        defer { MockURLProtocol.unregister(id: id) }

        let repo = APIDeliveryRepository(apiClient: client, roleProvider: { .resident })
        await #expect(throws: APIError.self) {
            _ = try await repo.markAsPickedUp(id: Self.recordID)
        }
    }

    @Test func reservationAvailabilityUsesAnonymizedCrossApartmentSlots() async throws {
        let (client, id) = makeClient { request in
            #expect(request.url?.path == "/api/v1/reservations/availability")
            return try self.jsonResponse(request, object: [
                "bookedSlots": [
                    ["startTime": "19:00", "endTime": "23:00"]
                ]
            ])
        }
        defer { MockURLProtocol.unregister(id: id) }

        let fixedNow = Date(timeIntervalSince1970: 1_800_000_000)
        let futureDate = fixedNow.addingTimeInterval(86_400 * 2)
        let repo = APIReservationRepository(apiClient: client, now: { fixedNow })

        let slots = try await repo.getBookedSlots(area: .partyRoom, date: futureDate)
        #expect(slots == [ReservationBookedSlot(startTime: "19:00", endTime: "23:00")])

        let overlapping = try await repo.checkAvailability(
            area: .partyRoom,
            date: futureDate,
            startTime: "20:00",
            endTime: "22:00"
        )
        #expect(overlapping == false)

        let free = try await repo.checkAvailability(
            area: .partyRoom,
            date: futureDate,
            startTime: "10:00",
            endTime: "14:00"
        )
        #expect(free == true)
    }

    @Test func staffCreationIncludesSelectedApartmentIdAndRequiresSelection() async throws {
        var sentApartmentId: String?
        let (client, id) = makeClient { request in
            let body = MockURLProtocol.bodyData(from: request)
                .flatMap { try? JSONSerialization.jsonObject(with: $0) as? [String: Any] } ?? [:]
            sentApartmentId = body["apartmentId"] as? String
            return try self.jsonResponse(request, statusCode: 201, object: [
                "id": Self.recordID.uuidString.lowercased(),
                "name": "Carlos",
                "phone": "11988887777",
                "arrivalDate": "2027-01-10T10:00:00.000Z",
                "expirationDate": "2027-01-10T12:00:00.000Z",
                "accessCode": "ABC123",
                "status": "pending",
                "visitorType": "guest"
            ])
        }
        defer { MockURLProtocol.unregister(id: id) }

        let visitor = Visitor(
            name: "Carlos",
            phone: "11988887777",
            arrivalDate: Date().addingTimeInterval(3600),
            expirationDate: Date().addingTimeInterval(7200),
            accessCode: "ABC123",
            visitorType: .guest
        )

        let repoWithoutSelection = APIVisitorRepository(
            apiClient: client,
            apartmentIdProvider: { nil },
            roleProvider: { .staff }
        )
        await #expect(throws: APIError.self) {
            _ = try await repoWithoutSelection.createVisitor(visitor)
        }

        let repoWithSelection = APIVisitorRepository(
            apiClient: client,
            apartmentIdProvider: { Self.apartmentID },
            roleProvider: { .staff }
        )
        _ = try await repoWithSelection.createVisitor(visitor)
        #expect(sentApartmentId == Self.apartmentID.uuidString.lowercased())
    }
}
