//
//  LoadingView.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import SwiftUI

struct LoadingView: View {
    let message: String?
    let style: LoadingStyle

    enum LoadingStyle: Equatable {
        case simple      // Just progress indicator
        case skeleton    // Skeleton screens
        case withMessage // Progress with message
    }

    init(message: String? = nil, style: LoadingStyle = .simple) {
        self.message = message
        self.style = style
    }

    var body: some View {
        Group {
            if style == .skeleton {
                VStack(spacing: Spacing.md) {
                    SkeletonView(height: 176, cornerRadius: CornerRadius.lg)
                    ForEach(0..<4, id: \.self) { _ in
                        SkeletonRow()
                    }
                }
                .padding(.horizontal, Spacing.page)
                .accessibilityHidden(true)
            } else {
                VStack(spacing: Spacing.md) {
                    ProgressView()
                        .tint(.brandPrimary)
                        .scaleEffect(1.2)

                    if let message {
                        Text(message)
                            .font(.body)
                            .foregroundColor(.secondaryText)
                            .multilineTextAlignment(.center)
                    }
                }
            }
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color.background)
        .accessibilityLabel(message ?? "Carregando")
    }
}

#Preview {
    VStack(spacing: 20) {
        LoadingView(message: "Carregando...", style: .simple)

        LoadingView(message: "Carregando dados...", style: .withMessage)

        LoadingView(style: .skeleton)
    }
}
