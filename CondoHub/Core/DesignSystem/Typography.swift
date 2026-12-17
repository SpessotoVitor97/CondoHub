//
//  Typography.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import SwiftUI

extension Font {
    static let largeTitle = Font.system(.largeTitle, design: .serif, weight: .bold)
    static let title1 = Font.system(.title, design: .serif, weight: .bold)
    static let title2 = Font.system(.title2, design: .serif, weight: .bold)
    static let title3 = Font.system(.title3, design: .serif, weight: .semibold)

    static let headline = Font.system(.headline, weight: .semibold)
    static let body = Font.system(.body)
    static let callout = Font.system(.callout)
    static let subheadline = Font.system(.subheadline)
    static let footnote = Font.system(.footnote)
    static let caption1 = Font.system(.caption)
    static let caption2 = Font.system(.caption2)
}

struct Typography {
    static let display = Font.system(.largeTitle, design: .serif, weight: .bold)
    static let sectionTitle = Font.system(.title3, design: .serif, weight: .semibold)
    static let data = Font.system(.title2, design: .rounded, weight: .bold)

    static func adaptive(
        _ style: Font.TextStyle,
        weight: Font.Weight = .regular,
        design: Font.Design = .default
    ) -> Font {
        Font.system(style, design: design, weight: weight)
    }
}
