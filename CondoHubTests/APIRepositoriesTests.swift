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

    @Test func staffApartmentSearchDebouncesEvenSingleCharacterQueriesButNotBlankInput() async throws {
        var delays: [Duration] = []
        let blank = try await StaffApartmentSearch.query(for: " \n") { delays.append($0) }
        #expect(blank.isEmpty)
        #expect(delays.isEmpty)

        let query = try await StaffApartmentSearch.query(for: "  M ") { delays.append($0) }
        #expect(query == "M")
        #expect(delays == [.milliseconds(250)])
    }

    @Test(arguments: ["   ", "  M  ", "  Júlia + Silva  "])
    func apartmentSearchUsesServerMatchesAndOmitsBlankQuery(input: String) async throws {
        let expectedQuery = input.trimmingCharacters(in: .whitespacesAndNewlines)
        let (client, id) = makeClient { request in
            let url = try #require(request.url)
            #expect(request.httpMethod == "GET")
            #expect(request.value(forHTTPHeaderField: "Authorization") == "Bearer test-jwt")
            #expect(url.path == "/api/v1/apartments/search")
            let components = try #require(URLComponents(url: url, resolvingAgainstBaseURL: false))
            let items = try #require(components.queryItems)
            #expect(items.first { $0.name == "q" }?.value == (expectedQuery.isEmpty ? nil : expectedQuery))
            #expect(items.contains(URLQueryItem(name: "limit", value: "100")))
            #expect(items.contains(URLQueryItem(name: "offset", value: "0")))
            #expect(!(components.percentEncodedQuery ?? "").contains("+"))
            return try self.jsonResponse(request, object: [[
                "id": Self.apartmentID.uuidString.lowercased(),
                "number": "304",
                "building": "Torre A",
                "floor": 3,
                "parkingSpaces": []
            ]])
        }
        defer { MockURLProtocol.unregister(id: id) }

        let repository = APIApartmentRepository(apiClient: client)
        let results = try await repository.searchApartments(query: input)
        #expect(results.map(\.number) == ["304"])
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
                #expect(body["authorName"] == nil)
                #expect(body["authorApartment"] == nil)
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
            if path.hasPrefix("/api/v1/apartments") {
                Issue.record("Resident community posting must not request an apartment")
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

        let communityRepo = APICommunityRepository(
            apiClient: client,
            apartmentIdProvider: { Self.apartmentID },
            roleProvider: { .resident }
        )
        let post = try await communityRepo.createPost(CommunityPost(
            title: "Vendo bicicleta",
            body: "Pouco usada",
            category: .forSale,
            authorName: "Vitor",
            authorApartment: "304"
        ))
        #expect(post.category == .forSale)
        #expect(post.authorApartment == "304")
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

    @Test func reservationsUseCondoTimeZoneAcrossUTCMidnight() async throws {
        let now = try APIDateCodec.parseDateTime("2034-04-18T20:00:00Z")
        let start = try APIDateCodec.parseDateTime("2034-04-18T21:00:00Z")
        let row: [String: Any] = [
            "id": Self.recordID.uuidString.lowercased(),
            "area": "party_room",
            "date": "2034-04-19",
            "startTime": "11:00",
            "endTime": "13:00",
            "status": "confirmed",
            "reservationCode": "RES-003",
            "fee": 150
        ]
        let (client, id) = makeClient { request in
            switch request.url?.path {
            case "/api/v1/condo/settings":
                #expect(request.value(forHTTPHeaderField: "Authorization") == "Bearer test-jwt")
                return try self.jsonResponse(request, object: ["timeZone": "Pacific/Kiritimati"])
            case "/api/v1/reservations/availability":
                let url = try #require(request.url)
                let query = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems
                #expect(query?.first { $0.name == "date" }?.value == "2034-04-19")
                return try self.jsonResponse(request, object: [])
            case "/api/v1/reservations" where request.httpMethod == "POST":
                let data = try #require(MockURLProtocol.bodyData(from: request))
                let body = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
                #expect(body["date"] as? String == "2034-04-19")
                return try self.jsonResponse(request, status: 201, object: row)
            default:
                #expect(request.url?.path == "/api/v1/reservations")
                return try self.jsonResponse(request, object: [row])
            }
        }
        defer { MockURLProtocol.unregister(id: id) }

        let settings = FacilityTimeZone(apiClient: client, tokenProvider: { "test-jwt" })
        let repo = APIReservationRepository(apiClient: client, now: { now }, resolveTimeZone: settings.resolve)
        let upcoming = try await repo.getUpcomingReservations()
        let reservation = try #require(upcoming.first)
        #expect(reservation.facilityTimeZone?.identifier == "Pacific/Kiritimati")
        #expect(reservation.startDate == start)
        let dashboard = HomeUseCase().getUpcomingItems(from: [], reservations: upcoming, maintenanceRequests: [])
        #expect(dashboard.first?.timeZone == reservation.facilityTimeZone)
        #expect(dashboard.first?.date == start)
        #expect(try await repo.checkAvailability(area: .partyRoom, date: start, startTime: "09:00", endTime: "10:00") == false)
        let created = try await repo.createReservation(Reservation(
            area: .partyRoom, date: start, startTime: "11:00", endTime: "13:00"
        ))
        #expect(created.startDate == start)
    }

    @Test func reservationCreationUsesTheTimeZoneDisplayedByTheForm() async throws {
        let formZone = try #require(TimeZone(identifier: "Asia/Tokyo"))
        let changedDeviceZone = try #require(TimeZone(identifier: "America/Los_Angeles"))
        let selectedDay = try APIDateCodec.parseDateOnly("2034-04-19", timeZone: formZone)
        let now = try APIDateCodec.parseDateTime("2034-04-18T17:00:00Z")
        let (client, id) = makeClient { request in
            if request.httpMethod == "GET" {
                let url = try #require(request.url)
                #expect(url.path == "/api/v1/reservations/availability")
                let query = URLComponents(url: url, resolvingAgainstBaseURL: false)?.queryItems
                #expect(query?.first { $0.name == "date" }?.value == "2034-04-19")
                return try self.jsonResponse(request, object: [])
            }
            #expect(request.httpMethod == "POST")
            #expect(request.url?.path == "/api/v1/reservations")
            let data = try #require(MockURLProtocol.bodyData(from: request))
            let body = try #require(JSONSerialization.jsonObject(with: data) as? [String: Any])
            #expect(body["date"] as? String == "2034-04-19")
            return try self.jsonResponse(request, status: 201, object: [
                "id": Self.recordID.uuidString.lowercased(),
                "area": "party_room",
                "date": "2034-04-19",
                "startTime": "11:00",
                "endTime": "13:00",
                "status": "confirmed",
                "reservationCode": "RES-004",
                "fee": 150
            ])
        }
        defer { MockURLProtocol.unregister(id: id) }

        let repo = APIReservationRepository(apiClient: client, now: { now }, resolveTimeZone: {
            Issue.record("Saving a form selection must not resolve a new time zone")
            return changedDeviceZone
        })
        let selection = Reservation(area: .partyRoom, date: selectedDay, startTime: "11:00", endTime: "13:00")
        selection.facilityTimeZone = formZone

        let created = try await repo.createReservation(selection)
        #expect(created.date == selectedDay)
        #expect(created.facilityTimeZone == formZone)
    }

    @Test(arguments: [403, 404, 200])
    func facilityTimeZoneFallsBackWhenSettingsCannotSupplyAZone(status: Int) async throws {
        let (client, id) = makeClient { request in
            #expect(request.url?.path == "/api/v1/condo/settings")
            return try self.jsonResponse(request, status: status, object: ["timeZone": "invalid-zone"])
        }
        defer { MockURLProtocol.unregister(id: id) }

        let settings = FacilityTimeZone(apiClient: client, tokenProvider: { "test-jwt" })
        #expect(await settings.resolve() == .current)
    }

    @Test func facilityTimeZoneRetriesFailedLookupAndCachesSuccess() async throws {
        let lock = NSLock()
        var requestCount = 0
        let (client, id) = makeClient { request in
            #expect(request.url?.path == "/api/v1/condo/settings")
            let attempt = lock.withLock {
                requestCount += 1
                return requestCount
            }
            if attempt == 1 {
                throw URLError(.notConnectedToInternet)
            }
            return try self.jsonResponse(request, object: ["timeZone": "Pacific/Kiritimati"])
        }
        defer { MockURLProtocol.unregister(id: id) }

        let settings = FacilityTimeZone(apiClient: client, tokenProvider: { "test-jwt" })
        let facilityZone = try #require(TimeZone(identifier: "Pacific/Kiritimati"))
        #expect(await settings.resolve() == .current)
        #expect(await settings.resolve() == facilityZone)
        #expect(await settings.resolve() == facilityZone)
        #expect(lock.withLock { requestCount } == 2)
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
            return try self.jsonResponse(request, object: [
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
