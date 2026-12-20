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

    static func date(on day: Date, time: String) -> Date? {
        guard let minutes = minutesSinceMidnight(time) else { return nil }
        return Calendar.current.date(bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: day)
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
    var startDate: Date {
        ReservationSchedule.date(on: date, time: startTime) ?? date
    }

    var endDate: Date {
        ReservationSchedule.date(on: date, time: endTime) ?? date
    }

    func isUpcoming(asOf now: Date) -> Bool {
        (status == .pending || status == .confirmed) && endDate > now
    }
}
