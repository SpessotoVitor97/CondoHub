//
//  EmptyState.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import SwiftUI

struct EmptyState: View {
    let imageName: String
    let title: String
    let message: String
    let actionTitle: String?
    let action: (() -> Void)?
    let color: Color

    init(imageName: String, title: String, message: String, actionTitle: String? = nil, action: (() -> Void)? = nil, color: Color = .brandBlue) {
        self.imageName = imageName
        self.title = title
        self.message = message
        self.actionTitle = actionTitle
        self.action = action
        self.color = color
    }

    var body: some View {
        VStack(spacing: Spacing.lg) {
            ZStack {
                Circle()
                    .fill(LinearGradient(
                        colors: [color.opacity(0.1), color.opacity(0.05)],
                        startPoint: .topLeading,
                        endPoint: .bottomTrailing
                    ))
                    .frame(width: 120, height: 120)

                Image(systemName: imageName)
                    .font(.system(size: 50))
                    .foregroundColor(color)
            }

            VStack(spacing: Spacing.sm) {
                Text(title)
                    .font(.headline)
                    .foregroundColor(.text)

                Text(message)
                    .font(.body)
                    .foregroundColor(.secondaryText)
                    .multilineTextAlignment(.center)
            }

            if let actionTitle = actionTitle, let action = action {
                PrimaryButton(title: actionTitle, action: action)
                    .padding(.horizontal, Spacing.xl)
            }
        }
        .padding(.horizontal, Spacing.xl)
        .padding(.vertical, Spacing.lg)
    }
}

// MARK: - Predefined Empty States
extension EmptyState {
    static func noDeliveries(onAction: (() -> Void)? = nil) -> EmptyState {
        EmptyState(
            imageName: "cube.box.fill",
            title: "Nenhuma encomenda",
            message: "Você não tem encomendas ativas no momento.",
            actionTitle: "Ver histórico",
            action: onAction,
            color: .brandBlue
        )
    }

    static func noPayments(onAction: (() -> Void)? = nil) -> EmptyState {
        EmptyState(
            imageName: "creditcard",
            title: "Nenhum pagamento",
            message: "Você não tem pagamentos pendentes.",
            actionTitle: "Ver métodos",
            action: onAction,
            color: .brandGreen
        )
    }

    static func noReservations(onAction: (() -> Void)? = nil) -> EmptyState {
        EmptyState(
            imageName: "calendar.badge.plus",
            title: "Sem reservas",
            message: "Faça sua primeira reserva de área comum.",
            actionTitle: "Reservar área",
            action: onAction,
            color: .brandBlue
        )
    }

    static func noMaintenance(onAction: (() -> Void)? = nil) -> EmptyState {
        EmptyState(
            imageName: "wrench",
            title: "Sem solicitações",
            message: "Você não tem solicitações de manutenção ativas.",
            actionTitle: "Nova solicitação",
            action: onAction,
            color: .brandOrange
        )
    }

    static func noVisitors(onAction: (() -> Void)? = nil) -> EmptyState {
        EmptyState(
            imageName: "person.badge.plus",
            title: "Sem visitantes",
            message: "Registre visitantes para dar acesso ao condomínio.",
            actionTitle: "Registrar visitante",
            action: onAction,
            color: .brandBlue
        )
    }

    static func noAnnouncements(onAction: (() -> Void)? = nil) -> EmptyState {
        EmptyState(
            imageName: "megaphone",
            title: "Sem anúncios",
            message: "Não há anúncios no momento.",
            actionTitle: "Atualizar",
            action: onAction,
            color: .brandOrange
        )
    }
}

#Preview {
    VStack(spacing: 20) {
        EmptyState(
            imageName: "tray",
            title: "Nenhum item",
            message: "Você ainda não possui itens nesta lista."
        )

        EmptyState.noDeliveries()

        EmptyState.noPayments()

        EmptyState.noReservations()
    }
}
