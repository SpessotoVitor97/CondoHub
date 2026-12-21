//
//  UpcomingItem.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation
import SwiftUI

/// Domain model representing an upcoming item for the home screen
/// Follows Single Responsibility Principle: only represents upcoming item data
struct UpcomingItem: Identifiable {
    let id: UUID
    let title: String
    let subtitle: String
    let date: Date
    let icon: String
    let color: Color
    var timeZone: TimeZone?
}