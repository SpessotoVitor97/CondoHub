//
//  ToastView.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import SwiftUI

enum ToastType {
    case success
    case warning
    case error
    case info

    var color: Color {
        switch self {
        case .success: return .brandGreen
        case .warning: return .brandOrange
        case .error: return .brandRed
        case .info: return .brandBlue
        }
    }

    var icon: String {
        switch self {
        case .success: return "checkmark.circle.fill"
        case .warning: return "exclamationmark.triangle.fill"
        case .error: return "xmark.circle.fill"
        case .info: return "info.circle.fill"
        }
    }
}

struct Toast: Identifiable {
    let id = UUID()
    let type: ToastType
    let message: String
    let duration: TimeInterval

    init(type: ToastType, message: String, duration: TimeInterval = 3.0) {
        self.type = type
        self.message = message
        self.duration = duration
    }
}

struct ToastView: View {
    let toast: Toast
    @Binding var isPresented: Bool

    var body: some View {
        HStack(spacing: Spacing.md) {
            Image(systemName: toast.type.icon)
                .foregroundColor(toast.type.color)
                .font(.title3)

            Text(toast.message)
                .font(.body)
                .foregroundColor(.text)

            Spacer()

            Button {
                withAnimation {
                    isPresented = false
                }
            } label: {
                Image(systemName: "xmark.circle.fill")
                    .foregroundColor(.secondaryText)
            }
        }
        .padding(Spacing.md)
        .background(Color.cardBackground)
        .cornerRadius(CornerRadius.md)
        .shadow(color: Color.black.opacity(0.15), radius: 10, x: 0, y: 4)
        .transition(.move(edge: .top).combined(with: .opacity))
        .onAppear {
            DispatchQueue.main.asyncAfter(deadline: .now() + toast.duration) {
                withAnimation {
                    isPresented = false
                }
            }
        }
    }
}

#Preview {
    VStack(spacing: 20) {
        ToastView(
            toast: Toast(type: .success, message: "Operação realizada com sucesso!"),
            isPresented: .constant(true)
        )

        ToastView(
            toast: Toast(type: .warning, message: "Atenção: verifique os dados."),
            isPresented: .constant(true)
        )

        ToastView(
            toast: Toast(type: .error, message: "Erro ao processar solicitação."),
            isPresented: .constant(true)
        )

        ToastView(
            toast: Toast(type: .info, message: "Informação importante."),
            isPresented: .constant(true)
        )
    }
    .padding()
}
