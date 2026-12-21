//
//  CondoHubUITests.swift
//  CondoHubUITests
//
//  Created by Vitor Spessoto on 09/09/26.
//

import XCTest

final class CondoHubUITests: XCTestCase {

    override func setUpWithError() throws {
        // Put setup code here. This method is called before the invocation of each test method in the class.

        // In UI tests it is usually best to stop immediately when a failure occurs.
        continueAfterFailure = false

        // In UI tests it’s important to set the initial state - such as interface orientation - required for your tests before they run. The setUp method is a good place to do this.
    }

    override func tearDownWithError() throws {
        // Put teardown code here. This method is called after the invocation of each test method in the class.
    }

    @MainActor
    func testResidentCanCreateVisitorInvite() throws {
        let app = XCUIApplication()
        app.launch()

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
        let app = XCUIApplication()
        app.launch()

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
        let app = XCUIApplication()
        app.launch()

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
        let app = XCUIApplication()
        app.launch()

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
        skipNotifications.tap()

        XCTAssertTrue(app.staticTexts["home.apartment"].waitForExistence(timeout: 10))
    }

    @MainActor
    func testLaunchPerformance() throws {
        // This measures how long it takes to launch your application.
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            XCUIApplication().launch()
        }
    }
}
