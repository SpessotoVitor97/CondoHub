//
//  ErrorBanner.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import SwiftUI

struct ErrorBanner: View {
    let error: AppError
    let onDismiss: () -> Void
    @State private var isPresented = true

    var body: some View {
        if isPresented {
            HStack(spacing: Spacing.md) {
                Image(systemName: errorIcon)
                    .foregroundColor(errorColor)

                VStack(alignment: .leading, spacing: 2) {
                    Text(errorTitle)
                        .font(.headline)
                        .foregroundColor(.text)

                    Text(errorMessage)
                        .font(.caption)
                        .foregroundColor(.secondaryText)
                }

                Spacer()

                Button {
                    withAnimation {
                        isPresented = false
                    }
                    onDismiss()
                } label: {
                    Image(systemName: "xmark.circle.fill")
                        .foregroundColor(.secondaryText)
                }
            }
            .padding(Spacing.md)
            .background(errorColor.opacity(0.1))
            .cornerRadius(CornerRadius.md)
            .shadow(color: errorColor.opacity(0.2), radius: 8, x: 0, y: 4)
            .transition(.move(edge: .top).combined(with: .opacity))
            .onAppear {
                DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
                    withAnimation {
                        isPresented = false
                    }
                    onDismiss()
                }
            }
        }
    }

    private var errorColor: Color {
        switch error {
        case .networkError:
            return .brandOrange
        case .dataError:
            return .brandRed
        case .validationError:
            return .brandOrange
        case .authenticationError:
            return .brandRed
        case .unknownError:
            return .brandRed
        }
    }

    private var errorIcon: String {
        switch error {
        case .networkError:
            return "wifi.exclamationmark"
        case .dataError:
            return "exclamationmark.triangle.fill"
        case .validationError:
            return "text.badge.exclamationmark"
        case .authenticationError:
            return "lock.fill"
        case .unknownError:
            return "questionmark.circle.fill"
        }
    }

    private var errorTitle: String {
        switch error {
        case .networkError:
            return "Erro de conexão"
        case .dataError:
            return "Erro de dados"
        case .validationError:
            return "Erro de validação"
        case .authenticationError:
            return "Erro de autenticação"
        case .unknownError:
            return "Erro desconhecido"
        }
    }

    private var errorMessage: String {
        switch error {
        case .networkError(let message),
             .dataError(let message),
             .validationError(let message),
             .authenticationError(let message),
             .unknownError(let message):
            return message
        }
    }
}

#Preview {
    VStack(spacing: 20) {
        ErrorBanner(
            error: .networkError("Erro de conexão"),
            onDismiss: { print("Dismiss") }
        )

        ErrorBanner(
            error: .dataError("Dados não encontrados"),
            onDismiss: { print("Dismiss") }
        )
    }
    .padding()
}
