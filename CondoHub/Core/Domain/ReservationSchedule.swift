import Foundation

enum ReservationSchedule {
    static func minutesSinceMidnight(_ value: String) -> Int? {
        let components = value.split(separator: ":")
        guard components.count == 2,
              let hour = Int(components[0]),
              let minute = Int(components[1]),
              (0...23).contains(hour),
              (0...59).contains(minute) else {
            return nil
        }
        return hour * 60 + minute
    }

    static func calendar(in timeZone: TimeZone) -> Calendar {
        var calendar = Calendar(identifier: .gregorian)
        calendar.timeZone = timeZone
        return calendar
    }

    static func date(on day: Date, time: String, calendar: Calendar = .current) -> Date? {
        guard let minutes = minutesSinceMidnight(time) else { return nil }
        return calendar.date(bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: day)
    }

    static func upcoming(_ reservations: [Reservation], asOf now: Date) -> [Reservation] {
        reservations.filter { $0.isUpcoming(asOf: now) }
            .sorted { $0.startDate < $1.startDate }
    }

    static func history(_ reservations: [Reservation], asOf now: Date) -> [Reservation] {
        reservations.filter { !$0.isUpcoming(asOf: now) }
            .sorted { $0.startDate > $1.startDate }
    }
}

extension Reservation {
    private var facilityCalendar: Calendar {
        facilityTimeZone.map(ReservationSchedule.calendar(in:)) ?? .current
    }

    var startDate: Date {
        ReservationSchedule.date(on: date, time: startTime, calendar: facilityCalendar) ?? date
    }

    var endDate: Date {
        ReservationSchedule.date(on: date, time: endTime, calendar: facilityCalendar) ?? date
    }

    func isUpcoming(asOf now: Date) -> Bool {
        (status == .pending || status == .confirmed) && endDate > now
    }
}
