import Foundation
import Testing
@testable import CondoHub

struct DemoDateParserTests {
    @Test func parsesDateOnlyValuesWithoutUsingTheCurrentDate() throws {
        let payment = PaymentDTO(
            id: UUID(),
            referenceMonth: "Dezembro 2026",
            amount: 1248.50,
            dueDate: "2026-12-10",
            paidDate: nil,
            status: .pending,
            paymentMethod: nil
        )

        let model = try payment.toModel()
        let components = Calendar.current.dateComponents([.year, .month, .day], from: model.dueDate)

        #expect(components.year == 2026)
        #expect(components.month == 12)
        #expect(components.day == 10)
    }

    @Test func reservationDTOUsesClockTimeInsteadOfDatePrefix() throws {
        let dto = ReservationDTO(
            id: UUID(),
            facilityName: "Party Room",
            reservationDate: "2026-12-12T19:00:00",
            endTime: "2026-12-12T23:00:00",
            status: "confirmed",
            numberOfPeople: 4,
            residentName: "Vitor",
            notes: nil
        )

        let reservation = try dto.toModel()

        #expect(reservation.startTime == "19:00")
        #expect(reservation.endTime == "23:00")
    }

    @Test func rejectsInvalidDateValues() {
        #expect(DemoDateParser.parse("not-a-date") == nil)
    }
}
