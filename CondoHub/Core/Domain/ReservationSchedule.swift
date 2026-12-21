import Foundation

struct ReservationBookedSlot: Equatable, Hashable, Sendable {
    let startTime: String
    let endTime: String
}

enum ReservationSchedule {
    static func startTimeOptions(for area: ReservationArea) -> [String] {
        guard let hours = openingHours(for: area) else { return [] }
        return startMinutes(in: hours).map(formattedTime)
    }

    static func endTimeOptions(for area: ReservationArea, startTime: String) -> [String] {
        guard let hours = openingHours(for: area),
              let start = minutesSinceMidnight(startTime),
              hours.contains(start) else { return [] }

        return startMinutes(in: hours)
            .filter { $0 > start }
            .map(formattedTime) + [formattedTime(hours.upperBound)]
    }

    static func containsStartTime(_ time: String, for area: ReservationArea) -> Bool {
        guard let hours = openingHours(for: area), let start = minutesSinceMidnight(time) else {
            return false
        }
        return hours.contains(start)
    }

    static func proposedRange(
        for area: ReservationArea,
        on day: Date,
        startTime: String,
        endTime: String,
        asOf now: Date
    ) -> Range<Int>? {
        guard let hours = openingHours(for: area),
              let start = minutesSinceMidnight(startTime),
              let end = minutesSinceMidnight(endTime),
              hours.contains(start), start < end, end <= hours.upperBound,
              let startDate = date(on: day, minutes: start), startDate >= now else {
            return nil
        }
        return start..<end
    }

    static func hasConflict(with range: Range<Int>, in bookedSlots: [ReservationBookedSlot]) -> Bool {
        bookedSlots.contains { slot in
            guard let start = minutesSinceMidnight(slot.startTime),
                  let end = minutesSinceMidnight(slot.endTime) else { return false }

            return range.lowerBound < end && start < range.upperBound
        }
    }

    static func bookedSlots(from reservations: [Reservation], for area: ReservationArea, on day: Date) -> [ReservationBookedSlot] {
        reservations
            .filter { reservation in
                reservation.area == area &&
                Calendar.current.isDate(reservation.date, inSameDayAs: day) &&
                (reservation.status == .confirmed || reservation.status == .pending)
            }
            .map { ReservationBookedSlot(startTime: $0.startTime, endTime: $0.endTime) }
            .sorted { $0.startTime < $1.startTime }
    }

    private static func openingHours(for area: ReservationArea) -> Range<Int>? {
        let values = area.openingHours.split(separator: "-").map { $0.trimmingCharacters(in: .whitespaces) }
        guard values.count == 2,
              let opening = minutesSinceMidnight(values[0]),
              let closing = minutesSinceMidnight(values[1]),
              opening < closing else { return nil }
        return opening..<closing
    }

    private static func formattedTime(_ minutes: Int) -> String {
        String(format: "%02d:%02d", minutes / 60, minutes % 60)
    }

    private static func startMinutes(in hours: Range<Int>) -> StrideTo<Int> {
        stride(from: hours.lowerBound, to: hours.upperBound, by: 30)
    }

    private static func minutesSinceMidnight(_ value: String) -> Int? {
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
        return date(on: day, minutes: minutes)
    }

    private static func date(on day: Date, minutes: Int) -> Date? {
        Calendar.current.date(bySettingHour: minutes / 60, minute: minutes % 60, second: 0, of: day)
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
