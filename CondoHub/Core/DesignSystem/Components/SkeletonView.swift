//
//  SkeletonView.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import SwiftUI

/// A skeleton view for loading states
struct SkeletonView: View {
    let width: CGFloat?
    let height: CGFloat
    let cornerRadius: CGFloat

    init(width: CGFloat? = nil, height: CGFloat, cornerRadius: CGFloat = CornerRadius.sm) {
        self.width = width
        self.height = height
        self.cornerRadius = cornerRadius
    }

    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius, style: .continuous)
            .fill(Color.tertiaryBackground)
            .frame(width: width, height: height)
            .overlay {
                ShimmerEffect()
                    .clipShape(RoundedRectangle(cornerRadius: cornerRadius, style: .continuous))
            }
    }
}

/// A skeleton card
struct SkeletonCard: View {
    let padding: CGFloat = Spacing.md

    var body: some View {
        VStack(spacing: Spacing.md) {
            SkeletonView(height: 120, cornerRadius: CornerRadius.md)

            HStack(spacing: Spacing.md) {
                SkeletonView(width: 50, height: 50, cornerRadius: 25)

                VStack(alignment: .leading, spacing: Spacing.sm) {
                    SkeletonView(height: 16, cornerRadius: 4)
                        .frame(maxWidth: 150)
                    SkeletonView(height: 12, cornerRadius: 4)
                        .frame(maxWidth: 100)
                }

                Spacer()
            }
        }
        .padding(padding)
        .background(Color.cardBackground, in: RoundedRectangle(cornerRadius: CornerRadius.lg, style: .continuous))
    }
}

/// A skeleton row for list items
struct SkeletonRow: View {
    let iconSize: CGFloat = 50
    let showSecondaryInfo: Bool = true

    var body: some View {
        HStack(spacing: Spacing.md) {
            SkeletonView(width: iconSize, height: iconSize, cornerRadius: iconSize / 2)

            VStack(alignment: .leading, spacing: Spacing.sm) {
                SkeletonView(height: 16, cornerRadius: 4)
                    .frame(maxWidth: 180)

                if showSecondaryInfo {
                    SkeletonView(height: 12, cornerRadius: 4)
                        .frame(maxWidth: 120)
                }
            }

            Spacer()

            SkeletonView(width: 60, height: 24, cornerRadius: 12)
        }
        .padding(.vertical, Spacing.sm)
    }
}

/// A skeleton summary for stats cards
struct SkeletonSummary: View {
    var body: some View {
        HStack(spacing: Spacing.lg) {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                SkeletonView(height: 12, cornerRadius: 4)
                    .frame(maxWidth: 80)
                SkeletonView(height: 24, cornerRadius: 4)
                    .frame(maxWidth: 100)
            }

            Divider()
                .frame(height: 40)

            VStack(alignment: .leading, spacing: Spacing.sm) {
                SkeletonView(height: 12, cornerRadius: 4)
                    .frame(maxWidth: 80)
                SkeletonView(height: 24, cornerRadius: 4)
                    .frame(maxWidth: 60)
            }
        }
    }
}

/// A skeleton quick action button
struct SkeletonQuickAction: View {
    var body: some View {
        VStack(spacing: Spacing.sm) {
            SkeletonView(width: 60, height: 60, cornerRadius: 30)
            SkeletonView(height: 12, cornerRadius: 4)
                .frame(maxWidth: 60)
        }
    }
}

#Preview {
    VStack(spacing: 20) {
        Text("Skeleton Components")
            .font(.headline)

        SkeletonCard()
            .padding()

        SkeletonRow()
            .padding()

        SkeletonSummary()
            .padding()

        HStack {
            SkeletonQuickAction()
            SkeletonQuickAction()
            SkeletonQuickAction()
        }
    }
    .padding()
}
