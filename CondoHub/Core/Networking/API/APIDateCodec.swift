//
//  APIDateCodec.swift
//  CondoHub
//

import Foundation

enum APIDateCodec {
    static func formatDateTime(_ date: Date) -> String {
        let formatter = ISO8601DateFormatter()
        formatter.timeZone = TimeZone(secondsFromGMT: 0)
        formatter.formatOptions = [.withInternetDateTime, .withFractionalSeconds]
        return formatter.string(from: date)
    }

    static func formatDateOnly(_ date: Date, timeZone: TimeZone = .current) -> String {
        dateOnlyFormatter(timeZone: timeZone).string(from: date)
    }

    private static func dateOnlyFormatter(timeZone: TimeZone) -> DateFormatter {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.timeZone = timeZone
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter
    }

    static func parseDateTime(_ value: String) throws -> Date {
        try DemoDateParser.parseRequired(value)
    }

    static func parseOptionalDateTime(_ value: String?) throws -> Date? {
        try DemoDateParser.parseOptional(value)
    }

    static func parseDateOnly(_ value: String, timeZone: TimeZone) throws -> Date {
        let formatter = dateOnlyFormatter(timeZone: timeZone)
        guard let date = formatter.date(from: value), formatter.string(from: date) == value else {
            throw DemoDateParsingError.invalidDate(value)
        }
        return date
    }
}
