import SwiftUI

struct AppPageBackground: ViewModifier {
    func body(content: Content) -> some View {
        content
            .background(Color.background.ignoresSafeArea())
            .tint(.brandPrimary)
    }
}

extension View {
    func appPageBackground() -> some View {
        modifier(AppPageBackground())
    }
}

struct PressableButtonStyle: ButtonStyle {
    func makeBody(configuration: Configuration) -> some View {
        configuration.label
            .scaleEffect(configuration.isPressed ? 0.98 : 1)
            .opacity(configuration.isPressed ? 0.88 : 1)
            .animation(AppAnimations.buttonPress, value: configuration.isPressed)
    }
}
