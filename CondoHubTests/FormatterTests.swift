import Foundation
import Testing
@testable import CondoHub

@MainActor
struct FormatterTests {
    @Test func relativeDateNeverShowsNegativeDayCountsForFutureDates() async throws {
        let formatter = CondoHub.Formatter.shared
        let calendar = Calendar.current
        let now = Date()
        let tomorrow = try #require(calendar.date(byAdding: .day, value: 1, to: now))
        let nextWeek = try #require(calendar.date(byAdding: .day, value: 6, to: now))
        let threeDaysAgo = try #require(calendar.date(byAdding: .day, value: -3, to: now))

        #expect(formatter.formatRelativeDate(now) == "Hoje")
        #expect(formatter.formatRelativeDate(tomorrow) == "Amanhã")
        #expect(formatter.formatRelativeDate(nextWeek) == formatter.formatDate(nextWeek))
        #expect(formatter.formatRelativeDate(threeDaysAgo) == "Há 3 dias")
    }
}
