//
//  ErrorView.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import SwiftUI

struct ErrorView: View {
    let error: AppError
    let onRetry: (() -> Void)?
    let onDismiss: (() -> Void)?

    init(error: AppError, onRetry: (() -> Void)? = nil, onDismiss: (() -> Void)? = nil) {
        self.error = error
        self.onRetry = onRetry
        self.onDismiss = onDismiss
    }

    var body: some View {
        VStack(spacing: Spacing.xl) {
            // Error icon
            ZStack {
                Circle()
                    .fill(errorColor.opacity(0.15))
                    .frame(width: 120, height: 120)

                Image(systemName: errorIcon)
                    .font(.system(size: 50))
                    .foregroundColor(errorColor)
            }

            // Error message
            VStack(spacing: Spacing.sm) {
                Text(errorTitle)
                    .font(.headline)
                    .foregroundColor(.text)

                Text(errorMessage)
                    .font(.body)
                    .foregroundColor(.secondaryText)
                    .multilineTextAlignment(.center)

                if let recovery = error.recoverySuggestion {
                    Text(recovery)
                        .font(.caption)
                        .foregroundColor(.secondaryText)
                        .multilineTextAlignment(.center)
                }
            }

            // Action buttons
            HStack(spacing: Spacing.md) {
                if let onRetry = onRetry {
                    PrimaryButton(title: "Tentar novamente", action: onRetry)
                }

                if let onDismiss = onDismiss {
                    SecondaryButton(title: "Fechar", action: onDismiss)
                }
            }
        }
        .padding(Spacing.xl)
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
        ErrorView(
            error: .networkError("Não foi possível conectar ao servidor."),
            onRetry: { print("Retry") },
            onDismiss: { print("Dismiss") }
        )

        ErrorView(
            error: .dataError("Nenhum dado disponível."),
            onRetry: { print("Retry") }
        )
    }
}
