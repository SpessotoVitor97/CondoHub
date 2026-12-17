import SwiftUI

struct FilterTabs<Option: Hashable>: View {
    let title: String
    let options: [Option]
    @Binding var selection: Option
    let label: (Option) -> String

    var body: some View {
        HStack(spacing: 4) {
            ForEach(options, id: \.self) { option in
                let isSelected = option == selection

                Button {
                    withAnimation(.snappy(duration: 0.2)) {
                        selection = option
                    }
                } label: {
                    Text(label(option))
                        .font(.subheadline.weight(.semibold))
                        .foregroundColor(isSelected ? .text : .secondaryText)
                        .frame(maxWidth: .infinity, minHeight: 42)
                        .background {
                            if isSelected {
                                Capsule()
                                    .fill(Color.cardBackground)
                                    .shadow(color: Color.text.opacity(0.06), radius: 5, x: 0, y: 2)
                            }
                        }
                        .contentShape(Capsule())
                }
                .buttonStyle(.plain)
                .accessibilityLabel(label(option))
                .accessibilityValue(isSelected ? "Selecionado" : "")
            }
        }
        .padding(4)
        .background(Color.secondaryBackground, in: Capsule())
        .accessibilityElement(children: .contain)
        .accessibilityLabel(title)
    }
}
