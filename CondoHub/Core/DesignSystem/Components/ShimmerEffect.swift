//
//  ShimmerEffect.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import SwiftUI

/// A shimmer effect for skeleton loading animations
struct ShimmerEffect: View {
    @State private var phase: CGFloat = 0

    var body: some View {
        LinearGradient(
            gradient: Gradient(colors: [
                Color.tertiaryBackground.opacity(0.2),
                Color.cardBackground.opacity(0.8),
                Color.tertiaryBackground.opacity(0.2)
            ]),
            startPoint: UnitPoint(x: phase - 1, y: 0),
            endPoint: UnitPoint(x: phase, y: 0)
        )
        .onAppear {
            withAnimation(.linear(duration: 1.5).repeatForever(autoreverses: false)) {
                phase = 1
            }
        }
    }
}

#Preview {
    VStack(spacing: 20) {
        Rectangle()
            .fill(Color.gray.opacity(0.3))
            .frame(height: 100)
            .cornerRadius(12)

        HStack {
            Circle()
                .fill(Color.gray.opacity(0.3))
                .frame(width: 50, height: 50)

            VStack(alignment: .leading, spacing: 8) {
                Rectangle()
                    .fill(Color.gray.opacity(0.3))
                    .frame(height: 16)
                    .frame(maxWidth: 200)

                Rectangle()
                    .fill(Color.gray.opacity(0.3))
                    .frame(height: 12)
                    .frame(maxWidth: 150)
            }
        }
    }
    .padding()
}
