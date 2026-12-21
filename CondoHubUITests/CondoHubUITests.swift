//
//  CondoHubUITests.swift
//  CondoHubUITests
//
//  Created by Vitor Spessoto on 09/09/26.
//

import XCTest
import Network

final class CondoHubUITests: XCTestCase {

    override func setUpWithError() throws {
        continueAfterFailure = false
        XCUIDevice.shared.orientation = .portrait
    }

    override func tearDownWithError() throws {}

    private func launchMockApp() -> XCUIApplication {
        let app = XCUIApplication()
        app.launchArguments = ["--mock-api"]
        app.launch()
        return app
    }

    private func dismissSavePasswordPromptIfPresent(in app: XCUIApplication, before element: XCUIElement) {
        let springboard = XCUIApplication(bundleIdentifier: "com.apple.springboard")
        let candidates = [
            app.buttons["Not Now"],
            springboard.buttons["Not Now"]
        ]
        for button in candidates where button.waitForExistence(timeout: 1.5) {
            button.tap()
            let gone = XCTNSPredicateExpectation(
                predicate: NSPredicate(format: "exists == false"),
                object: button
            )
            _ = XCTWaiter.wait(for: [gone], timeout: 3)
            break
        }
        // On iOS 26+, the "Save Password?" sheet is hosted by a separate system service
        // outside SpringBoard and blocks hit-testing on underlying controls.
        if !element.isHittable {
            app.coordinate(withNormalizedOffset: CGVector(dx: 0.31, dy: 0.625)).tap()
            let hittable = XCTNSPredicateExpectation(
                predicate: NSPredicate(format: "isHittable == true"),
                object: element
            )
            _ = XCTWaiter.wait(for: [hittable], timeout: 3)
        }
    }

    private func completeNotificationOnboarding(in app: XCUIApplication, timeout: TimeInterval = 5) {
        let skipNotifications = app.buttons["notifications.skip"]
        XCTAssertTrue(skipNotifications.waitForExistence(timeout: timeout))
        for _ in 0..<3 {
            dismissSavePasswordPromptIfPresent(in: app, before: skipNotifications)
            if skipNotifications.exists {
                skipNotifications.tap()
            }
            let gone = XCTNSPredicateExpectation(
                predicate: NSPredicate(format: "exists == false"),
                object: skipNotifications
            )
            if XCTWaiter.wait(for: [gone], timeout: 2) == .completed {
                return
            }
        }
    }

    @MainActor
    func testResidentCanCreateVisitorInvite() throws {
        let app = launchMockApp()

        let apartment = app.staticTexts["home.apartment"]
        XCTAssertTrue(apartment.waitForExistence(timeout: 10))
        XCTAssertEqual(apartment.label, "Torre A · apartamento 1204")

        let registerVisitor = app.buttons["home.registerVisitor"]
        XCTAssertTrue(registerVisitor.waitForExistence(timeout: 5))
        registerVisitor.tap()

        let addVisitor = app.buttons["visitors.add"]
        XCTAssertTrue(addVisitor.waitForExistence(timeout: 5))
        addVisitor.tap()

        let nameField = app.textFields["visitor.name"]
        XCTAssertTrue(nameField.waitForExistence(timeout: 5))
        nameField.tap()
        nameField.typeText("Ana Teste")

        let phoneField = app.textFields["visitor.phone"]
        phoneField.tap()
        phoneField.typeText("11900000000")

        let saveButton = app.buttons["visitor.save"]
        XCTAssertTrue(saveButton.isEnabled)
        saveButton.tap()

        let accessCode = app.staticTexts["visitor.accessCode"]
        XCTAssertTrue(accessCode.waitForExistence(timeout: 5))
        XCTAssertFalse(accessCode.label.isEmpty)

        app.buttons["visitor.done"].tap()
        app.buttons["feature.close"].tap()
        XCTAssertTrue(app.staticTexts["Ana Teste"].waitForExistence(timeout: 10))
    }

    @MainActor
    func testReservationFormRejectsTheSeededConflict() throws {
        let app = launchMockApp()

        let reservationAction = app.buttons["home.createReservation"]
        XCTAssertTrue(reservationAction.waitForExistence(timeout: 10))
        reservationAction.tap()

        let addReservation = app.buttons["reservations.add"]
        XCTAssertTrue(addReservation.waitForExistence(timeout: 5))
        addReservation.tap()

        let unavailableStatus = app.staticTexts["reservation.availability"]
        XCTAssertTrue(unavailableStatus.waitForExistence(timeout: 5))
        XCTAssertEqual(unavailableStatus.label, "Horário indisponível")

        let save = app.buttons["reservation.save"]
        XCTAssertTrue(save.exists)
        XCTAssertFalse(save.isEnabled)
    }

    @MainActor
    func testResidentCanCancelAConfirmedReservation() throws {
        let app = launchMockApp()

        let reservationAction = app.buttons["home.createReservation"]
        XCTAssertTrue(reservationAction.waitForExistence(timeout: 10))
        reservationAction.tap()

        let cancelReservation = app.buttons["reservations.cancel"]
        XCTAssertTrue(cancelReservation.waitForExistence(timeout: 5))
        cancelReservation.tap()

        let confirm = app.alerts.buttons["Confirmar"]
        XCTAssertTrue(confirm.waitForExistence(timeout: 5))
        confirm.tap()

        XCTAssertTrue(cancelReservation.waitForNonExistence(timeout: 5))
        XCTAssertFalse(app.buttons["reservations.row"].exists)

        app.buttons["Histórico"].tap()

        XCTAssertTrue(app.buttons["reservations.row"].waitForExistence(timeout: 5))
        let cancelledStatus = app.descendants(matching: .any)
            .matching(NSPredicate(format: "label CONTAINS %@", "Status: Cancelado"))
            .firstMatch
        XCTAssertTrue(cancelledStatus.waitForExistence(timeout: 5))
        XCTAssertFalse(cancelReservation.exists)
    }

    @MainActor
    func testSignInFinishesOnboardingBeforeShowingHome() throws {
        let app = launchMockApp()

        let profileTab = app.buttons["tab.profile"]
        XCTAssertTrue(profileTab.waitForExistence(timeout: 10))
        profileTab.tap()

        let signOut = app.buttons["profile.signOut"]
        XCTAssertTrue(signOut.waitForExistence(timeout: 5))
        for _ in 0..<3 where !signOut.isHittable {
            app.swipeUp()
        }
        signOut.tap()

        let start = app.buttons["welcome.continue"]
        XCTAssertTrue(start.waitForExistence(timeout: 5))
        start.tap()

        let email = app.textFields["signIn.email"]
        XCTAssertTrue(email.waitForExistence(timeout: 5))
        email.tap()
        email.typeText("resident@condohub.app")

        let password = app.secureTextFields["signIn.password"]
        password.tap()
        password.typeText("Demo1234\n")

        app.buttons["signIn.submit"].tap()

        let skipNotifications = app.buttons["notifications.skip"]
        XCTAssertTrue(skipNotifications.waitForExistence(timeout: 5))
        XCTAssertFalse(app.staticTexts["home.apartment"].exists)
        completeNotificationOnboarding(in: app, timeout: 5)

        XCTAssertTrue(app.staticTexts["home.apartment"].waitForExistence(timeout: 10))
    }

    @MainActor
    func testBackendLoginPersistsSessionAcrossAppRelaunch() throws {
        let server = try LocalStubAPIServer()
        defer { server.stop() }

        let baseURL = "http://127.0.0.1:\(server.port)"

        // First launch: clean Keychain -> must authenticate against backend API
        let app = XCUIApplication()
        app.launchArguments = ["--reset-auth-session"]
        app.launchEnvironment = ["CONDOHUB_API_BASE_URL": baseURL]
        app.launch()

        let start = app.buttons["welcome.continue"]
        XCTAssertTrue(start.waitForExistence(timeout: 10))
        start.tap()

        let email = app.textFields["signIn.email"]
        XCTAssertTrue(email.waitForExistence(timeout: 5))
        email.tap()
        email.typeText("resident@condohub.example")

        let password = app.secureTextFields["signIn.password"]
        password.tap()
        password.typeText("CondoHubLocal123\n")

        app.buttons["signIn.submit"].tap()

        completeNotificationOnboarding(in: app, timeout: 10)

        let apartment = app.staticTexts["home.apartment"]
        XCTAssertTrue(apartment.waitForExistence(timeout: 10))
        XCTAssertEqual(apartment.label, "Torre A · apartamento 304")

        // Relaunch app without resetting session -> must go straight to Home without auth screen
        app.terminate()
        let relaunchedApp = XCUIApplication()
        relaunchedApp.launchEnvironment = ["CONDOHUB_API_BASE_URL": baseURL]
        relaunchedApp.launch()

        let relaunchedApartment = relaunchedApp.staticTexts["home.apartment"]
        XCTAssertTrue(relaunchedApartment.waitForExistence(timeout: 10))
        XCTAssertEqual(relaunchedApartment.label, "Torre A · apartamento 304")
        XCTAssertFalse(relaunchedApp.buttons["welcome.continue"].exists)
    }

    @MainActor
    func testLaunchPerformance() throws {
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            let app = XCUIApplication()
            app.launchArguments = ["--mock-api"]
            app.launch()
        }
    }
}

// MARK: - Minimal Local HTTP Stub Server for Backend Integration UI Test

private final class LocalStubAPIServer {
    private let listener: NWListener
    private let queue = DispatchQueue(label: "com.condohub.uitest.stubserver")
    let port: UInt16

    init() throws {
        let listener = try NWListener(using: .tcp, on: .any)
        let queue = DispatchQueue(label: "com.condohub.uitest.stubserver")
        let ready = DispatchSemaphore(value: 0)
        var boundPort: UInt16 = 0

        listener.stateUpdateHandler = { state in
            if case .ready = state {
                boundPort = listener.port?.rawValue ?? 0
                ready.signal()
            }
        }
        listener.newConnectionHandler = { connection in
            Self.handle(connection, queue: queue)
        }
        listener.start(queue: queue)
        _ = ready.wait(timeout: .now() + 5)
        guard boundPort != 0 else {
            listener.cancel()
            throw NSError(domain: "LocalStubAPIServer", code: 1, userInfo: [NSLocalizedDescriptionKey: "Failed to bind port"])
        }
        self.listener = listener
        self.port = boundPort
    }

    func stop() {
        listener.cancel()
    }

    private static func handle(_ connection: NWConnection, queue: DispatchQueue) {
        connection.start(queue: queue)
        connection.receive(minimumIncompleteLength: 1, maximumLength: 65536) { data, _, _, _ in
            guard let data, let raw = String(data: data, encoding: .utf8) else {
                connection.cancel()
                return
            }
            let firstLine = raw.split(separator: "\r\n", maxSplits: 1).first ?? ""
            let parts = firstLine.split(separator: " ")
            let method = parts.count > 0 ? String(parts[0]) : "GET"
            let path = parts.count > 1 ? String(parts[1]).split(separator: "?").first.map(String.init) ?? "/" : "/"

            let (status, body) = Self.route(method: method, path: path)
            let response = "HTTP/1.1 \(status)\r\nContent-Type: application/json\r\nContent-Length: \(body.utf8.count)\r\nConnection: close\r\n\r\n\(body)"
            connection.send(content: response.data(using: .utf8), completion: .contentProcessed { _ in
                connection.cancel()
            })
        }
    }

    private static func route(method: String, path: String) -> (String, String) {
        let userJSON = """
        {"id":"11111111-1111-1111-1111-111111111111","name":"Vitor Morador","email":"resident@condohub.example","phone":"+55 11 99999-0000","role":"resident","avatar":null,"apartmentId":"22222222-2222-2222-2222-222222222222","isVerified":true,"isFaceIDEnabled":false}
        """

        switch (method, path) {
        case ("POST", "/api/v1/auth/login"):
            return ("200 OK", """
            {"accessToken":"ui-test-jwt-token","tokenType":"Bearer","expiresIn":3600,"user":\(userJSON)}
            """)
        case ("GET", "/api/v1/users/me"):
            return ("200 OK", userJSON)
        case ("GET", "/api/v1/apartments"):
            return ("200 OK", """
            [{"id":"22222222-2222-2222-2222-222222222222","number":"304","building":"Torre A","floor":3,"parkingSpaces":["G1-04"],"storageUnit":"D-04","householdMembers":[],"pets":[],"vehicles":[]}]
            """)
        case ("GET", "/api/v1/apartments/22222222-2222-2222-2222-222222222222"):
            return ("200 OK", """
            {"id":"22222222-2222-2222-2222-222222222222","number":"304","building":"Torre A","floor":3,"parkingSpaces":["G1-04"],"storageUnit":"D-04","householdMembers":[],"pets":[],"vehicles":[]}
            """)
        case ("GET", "/api/v1/payments"),
             ("GET", "/api/v1/maintenance"),
             ("GET", "/api/v1/deliveries"),
             ("GET", "/api/v1/visitors"),
             ("GET", "/api/v1/reservations"),
             ("GET", "/api/v1/announcements"),
             ("GET", "/api/v1/notifications"),
             ("GET", "/api/v1/documents"),
             ("GET", "/api/v1/community-posts"):
            return ("200 OK", "[]")
        default:
            return ("404 Not Found", "{\"error\":\"Route not found\"}")
        }
    }
}
