//
//  Animations.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import SwiftUI

/// Custom animation configurations for CondoHub
struct AppAnimations {
    // Standard spring animation
    static let spring = Animation.spring(response: 0.4, dampingFraction: 0.8)

    // Bouncy spring animation
    static let bouncy = Animation.spring(response: 0.5, dampingFraction: 0.6)

    // Smooth ease animation
    static let smooth = Animation.easeInOut(duration: 0.3)

    // Fast transition
    static let fast = Animation.easeOut(duration: 0.2)

    // Slow fade
    static let fade = Animation.easeIn(duration: 0.5)

    // Button press animation
    static let buttonPress = Animation.easeInOut(duration: 0.1)

    // List item appearance
    static let listItem = Animation.easeOut(duration: 0.3).delay(0.05)

    // Sheet presentation
    static let sheet = Animation.spring(response: 0.5, dampingFraction: 0.7)

    // Hero animation
    static let hero = Animation.easeInOut(duration: 0.4)
}

/// View modifier for standard spring animation
struct SpringAnimation: ViewModifier {
    let isPressed: Bool

    func body(content: Content) -> some View {
        content
            .scaleEffect(isPressed ? 0.95 : 1.0)
            .animation(AppAnimations.buttonPress, value: isPressed)
    }
}

/// View modifier for fade-in animation
struct FadeInAnimation: ViewModifier {
    @State private var opacity: Double = 0
    @State private var offset: CGFloat = 10

    func body(content: Content) -> some View {
        content
            .opacity(opacity)
            .offset(y: offset)
            .onAppear {
                withAnimation(AppAnimations.smooth) {
                    opacity = 1
                    offset = 0
                }
            }
    }
}

/// View modifier for slide-in animation
struct SlideInAnimation: ViewModifier {
    let edge: Edge
    @State private var offset: CGFloat

    init(edge: Edge = .leading) {
        self.edge = edge
        switch edge {
        case .leading, .trailing:
            self.offset = 50
        case .top, .bottom:
            self.offset = 30
        }
    }

    func body(content: Content) -> some View {
        content
            .offset(x: edge == .leading ? offset : edge == .trailing ? -offset : 0,
                    y: edge == .top ? offset : edge == .bottom ? -offset : 0)
            .onAppear {
                withAnimation(AppAnimations.spring) {
                    offset = 0
                }
            }
    }
}

extension View {
    /// Applies spring animation for button press
    func springAnimation(isPressed: Bool) -> some View {
        self.modifier(SpringAnimation(isPressed: isPressed))
    }

    /// Applies fade-in animation
    func fadeIn() -> some View {
        self.modifier(FadeInAnimation())
    }

    /// Applies slide-in animation from specified edge
    func slideIn(from edge: Edge = .leading) -> some View {
        self.modifier(SlideInAnimation(edge: edge))
    }
}

#Preview {
    VStack(spacing: 20) {
        Text("Spring Animation")
            .padding()
            .background(Color.brandBlue.opacity(0.1))
            .cornerRadius(12)

        Text("Fade In Animation")
            .padding()
            .background(Color.brandGreen.opacity(0.1))
            .cornerRadius(12)
            .fadeIn()

        Text("Slide In Animation")
            .padding()
            .background(Color.brandOrange.opacity(0.1))
            .cornerRadius(12)
            .slideIn(from: .leading)
    }
    .padding()
}
