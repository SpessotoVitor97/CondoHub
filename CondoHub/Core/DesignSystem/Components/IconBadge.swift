import SwiftUI

struct IconBadge: View {
    let icon: String
    let color: Color
    var size: CGFloat = 50
    var filled = false

    var body: some View {
        RoundedRectangle(cornerRadius: size * 0.32, style: .continuous)
            .fill(filled ? color : color.opacity(0.13))
            .frame(width: size, height: size)
            .overlay {
                Image(systemName: icon)
                    .font(.system(size: size * 0.38, weight: .semibold))
                    .foregroundColor(filled ? .white : color)
            }
            .accessibilityHidden(true)
    }
}
