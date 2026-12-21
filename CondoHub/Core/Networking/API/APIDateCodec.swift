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

    static func formatDateOnly(_ date: Date) -> String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.timeZone = .current
        formatter.dateFormat = "yyyy-MM-dd"
        return formatter.string(from: date)
    }

    static func parseDateTime(_ value: String) throws -> Date {
        try DemoDateParser.parseRequired(value)
    }

    static func parseOptionalDateTime(_ value: String?) throws -> Date? {
        try DemoDateParser.parseOptional(value)
    }

    static func parseDateOnly(_ value: String) throws -> Date {
        try DemoDateParser.parseRequired(value)
    }
}
