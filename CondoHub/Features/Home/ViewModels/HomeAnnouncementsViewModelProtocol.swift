//
//  HomeAnnouncementsViewModelProtocol.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation
import SwiftUI

/// Protocol for Home Announcements ViewModel
/// Follows Dependency Inversion Principle: high-level modules depend on abstractions
@MainActor
protocol HomeAnnouncementsViewModelProtocol: ObservableObject {
    // MARK: - Published Properties
    var announcements: [Announcement] { get }
    var importantAnnouncement: Announcement? { get }
    var recentAnnouncements: [Announcement] { get }
    var selectedAnnouncement: Announcement? { get }
    var error: AppError? { get }
    
    // MARK: - Public Methods
    func loadAnnouncements() async
    func selectAnnouncement(_ announcement: Announcement)
}