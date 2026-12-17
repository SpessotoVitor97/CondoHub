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

        let unavailableStatus = app.descendants(matching: .any)["reservation.availability"]
        XCTAssertTrue(unavailableStatus.waitForExistence(timeout: 5))
        XCTAssertEqual(unavailableStatus.label, "Horário indisponível")
    }

    @MainActor
    func testLaunchPerformance() throws {
        // This measures how long it takes to launch your application.
        measure(metrics: [XCTApplicationLaunchMetric()]) {
            XCUIApplication().launch()
        }
    }
}
