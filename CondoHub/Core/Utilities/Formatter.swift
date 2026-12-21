//
//  Formatter.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation

class Formatter {
    static let shared = Formatter()
    
    private let currencyFormatter: NumberFormatter
    private let dateFormatter: DateFormatter
    private let timeFormatter: DateFormatter
    private let dateTimeFormatter: DateFormatter
    private let phoneFormatter: PhoneNumberFormatter
    
    private init() {
        // Currency formatter for Brazilian Real
        currencyFormatter = NumberFormatter()
        currencyFormatter.numberStyle = .currency
        currencyFormatter.currencyCode = "BRL"
        currencyFormatter.locale = Locale(identifier: "pt_BR")
        
        // Date formatter
        dateFormatter = DateFormatter()
        dateFormatter.dateStyle = .medium
        dateFormatter.timeStyle = .none
        dateFormatter.locale = Locale(identifier: "pt_BR")
        
        // Time formatter
        timeFormatter = DateFormatter()
        timeFormatter.dateStyle = .none
        timeFormatter.timeStyle = .short
        timeFormatter.locale = Locale(identifier: "pt_BR")
        
        // Date time formatter
        dateTimeFormatter = DateFormatter()
        dateTimeFormatter.dateStyle = .medium
        dateTimeFormatter.timeStyle = .short
        dateTimeFormatter.locale = Locale(identifier: "pt_BR")
        
        phoneFormatter = PhoneNumberFormatter()
    }
    
    func formatCurrency(_ value: Double) -> String {
        return currencyFormatter.string(from: NSNumber(value: value)) ?? "R$ 0,00"
    }
    
    func formatDate(_ date: Date, timeZone: TimeZone? = nil) -> String {
        if let timeZone, let formatter = dateFormatter.copy() as? DateFormatter {
            formatter.timeZone = timeZone
            return formatter.string(from: date)
        }
        return dateFormatter.string(from: date)
    }
    
    func formatTime(_ date: Date) -> String {
        return timeFormatter.string(from: date)
    }
    
    func formatDateTime(_ date: Date) -> String {
        return dateTimeFormatter.string(from: date)
    }
    
    func formatRelativeDate(_ date: Date, timeZone: TimeZone? = nil) -> String {
        var calendar = Calendar.current
        if let timeZone {
            calendar.timeZone = timeZone
        }
        let now = Date()
        
        if calendar.isDateInToday(date) {
            return "Hoje"
        } else if calendar.isDateInYesterday(date) {
            return "Ontem"
        } else if calendar.isDateInTomorrow(date) {
            return "Amanhã"
        } else if let days = calendar.dateComponents([.day], from: date, to: now).day, (1..<7).contains(days) {
            return "Há \(days) dias"
        } else {
            return formatDate(date, timeZone: timeZone)
        }
    }
    
    func formatPhone(_ phone: String) -> String {
        return phoneFormatter.format(phone)
    }
    
    func formatFileSize(_ bytes: Int) -> String {
        let formatter = ByteCountFormatter()
        formatter.allowedUnits = [.useKB, .useMB, .useGB]
        formatter.countStyle = .file
        return formatter.string(fromByteCount: Int64(bytes))
    }
}

class PhoneNumberFormatter {
    func format(_ phone: String) -> String {
        let digits = phone.filter { $0.isNumber }
        
        if digits.count == 11 {
            // Format: (XX) XXXXX-XXXX
            let index = digits.index(digits.startIndex, offsetBy: 2)
            let areaCode = String(digits[..<index])
            
            let index2 = digits.index(digits.startIndex, offsetBy: 7)
            let firstPart = String(digits[index..<index2])
            
            let secondPart = String(digits[index2...])
            
            return "(\(areaCode)) \(firstPart)-\(secondPart)"
        } else if digits.count == 10 {
            // Format: (XX) XXXX-XXXX
            let index = digits.index(digits.startIndex, offsetBy: 2)
            let areaCode = String(digits[..<index])
            
            let index2 = digits.index(digits.startIndex, offsetBy: 6)
            let firstPart = String(digits[index..<index2])
            
            let secondPart = String(digits[index2...])
            
            return "(\(areaCode)) \(firstPart)-\(secondPart)"
        }
        
        return phone
    }
}
