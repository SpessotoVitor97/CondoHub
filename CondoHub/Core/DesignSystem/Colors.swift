//
//  Colors.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import SwiftUI
import UIKit

extension Color {
    static let brandPrimary = adaptive(
        light: UIColor(red: 0.12, green: 0.31, blue: 0.27, alpha: 1),
        dark: UIColor(red: 0.56, green: 0.80, blue: 0.69, alpha: 1)
    )
    static let brandFill = Color(red: 0.12, green: 0.31, blue: 0.27)
    static let brandBlue = brandPrimary
    static let brandGreen = Color(red: 0.31, green: 0.48, blue: 0.36)
    static let brandOrange = Color(red: 0.73, green: 0.46, blue: 0.22)
    static let brandRed = Color(red: 0.73, green: 0.31, blue: 0.24)
    static let brandPurple = Color(red: 0.45, green: 0.39, blue: 0.43)

    static let background = adaptive(
        light: UIColor(red: 0.96, green: 0.95, blue: 0.92, alpha: 1),
        dark: UIColor(red: 0.07, green: 0.12, blue: 0.10, alpha: 1)
    )
    static let secondaryBackground = adaptive(
        light: UIColor(red: 0.92, green: 0.92, blue: 0.87, alpha: 1),
        dark: UIColor(red: 0.11, green: 0.18, blue: 0.15, alpha: 1)
    )
    static let tertiaryBackground = adaptive(
        light: UIColor(red: 0.88, green: 0.89, blue: 0.83, alpha: 1),
        dark: UIColor(red: 0.16, green: 0.23, blue: 0.20, alpha: 1)
    )

    static let text = adaptive(
        light: UIColor(red: 0.10, green: 0.17, blue: 0.14, alpha: 1),
        dark: UIColor(red: 0.93, green: 0.93, blue: 0.86, alpha: 1)
    )
    static let secondaryText = adaptive(
        light: UIColor(red: 0.36, green: 0.43, blue: 0.39, alpha: 1),
        dark: UIColor(red: 0.69, green: 0.75, blue: 0.70, alpha: 1)
    )
    static let tertiaryText = adaptive(
        light: UIColor(red: 0.52, green: 0.57, blue: 0.53, alpha: 1),
        dark: UIColor(red: 0.51, green: 0.59, blue: 0.54, alpha: 1)
    )

    static let cardBackground = adaptive(
        light: UIColor(red: 0.99, green: 0.98, blue: 0.95, alpha: 1),
        dark: UIColor(red: 0.12, green: 0.19, blue: 0.16, alpha: 1)
    )
    static let divider = adaptive(
        light: UIColor(red: 0.84, green: 0.86, blue: 0.81, alpha: 1),
        dark: UIColor(red: 0.24, green: 0.31, blue: 0.27, alpha: 1)
    )
    static let border = divider.opacity(0.65)
    static let darkBackground = Color(red: 0.07, green: 0.12, blue: 0.10)
    static let darkCardBackground = Color(red: 0.12, green: 0.19, blue: 0.16)
    static let darkElevated = Color(red: 0.16, green: 0.23, blue: 0.20)

    static let success = brandGreen
    static let warning = brandOrange
    static let error = brandRed
    static let info = brandPrimary

    static let primaryGradient = LinearGradient(
        colors: [brandFill, Color(red: 0.22, green: 0.43, blue: 0.36)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    static let successGradient = LinearGradient(
        colors: [brandGreen, Color(red: 0.22, green: 0.37, blue: 0.28)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    static let warningGradient = LinearGradient(
        colors: [brandOrange, Color(red: 0.59, green: 0.34, blue: 0.16)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )
    static let errorGradient = LinearGradient(
        colors: [brandRed, Color(red: 0.55, green: 0.22, blue: 0.18)],
        startPoint: .topLeading,
        endPoint: .bottomTrailing
    )

    private static func adaptive(light: UIColor, dark: UIColor) -> Color {
        Color(
            uiColor: UIColor { traits in
                traits.userInterfaceStyle == .dark ? dark : light
            }
        )
    }
}
