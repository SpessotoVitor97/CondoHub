//
//  Colors.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import SwiftUI
import UIKit

extension Color {
    // Custom brand colors
    static let brandBlue = Color(red: 0.0, green: 0.48, blue: 0.96)
    static let brandGreen = Color(red: 0.2, green: 0.78, blue: 0.35)
    static let brandOrange = Color(red: 1.0, green: 0.58, blue: 0.0)
    static let brandRed = Color(red: 1.0, green: 0.23, blue: 0.19)
    static let brandPurple = Color(red: 0.5, green: 0.2, blue: 0.8)
    
    // Neutral colors
    static let background = Color(UIColor.systemBackground)
    static let secondaryBackground = Color(UIColor.secondarySystemBackground)
    static let tertiaryBackground = Color(UIColor.tertiarySystemBackground)
    
    static let text = Color(UIColor.label)
    static let secondaryText = Color(UIColor.secondaryLabel)
    static let tertiaryText = Color(UIColor.tertiaryLabel)
    
    // Light/Dark mode adaptive colors
    static let cardBackground = Color(UIColor.secondarySystemBackground)
    static let divider = Color(UIColor.separator)
}
