//
//  PaymentsView.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import SwiftUI

struct PaymentsView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel: PaymentsViewModel
    @State private var selectedTab: PaymentTab = .pending
    private let showsCloseButton: Bool

    enum PaymentTab: String, CaseIterable {
        case pending = "Pendentes"
        case history = "Histórico"
    }

    init(viewModel: PaymentsViewModel? = nil, showsCloseButton: Bool = false) {
        self.showsCloseButton = showsCloseButton
        if let viewModel = viewModel {
            self._viewModel = StateObject(wrappedValue: viewModel)
        } else {
            let container = DependencyContainer.shared
            self._viewModel = StateObject(wrappedValue: PaymentsViewModel(
                paymentRepository: container.paymentRepository,
                paymentsUseCase: container.paymentsUseCase
            ))
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Balance card
                balanceCard

                Text("Demonstração: nenhum pagamento será processado de verdade.")
                    .font(.footnote)
                    .foregroundColor(.secondaryText)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal, Spacing.md)
                    .padding(.top, Spacing.xs)

                // Tab selector
                FilterTabs(
                    title: "Pagamentos",
                    options: PaymentTab.allCases,
                    selection: $selectedTab,
                    label: { $0.rawValue }
                )
                .padding(.horizontal, Spacing.page)
                .padding(.top, Spacing.sm)

                // Content
                Group {
                    if viewModel.isLoading {
                        LoadingView(message: "Carregando pagamentos...")
                    } else if let error = viewModel.error {
                        ErrorView(
                            error: error,
                            onRetry: {
                                Task { await viewModel.loadPayments() }
                            }
                        )
                    } else if filteredPayments.isEmpty {
                        EmptyState(
                            imageName: "creditcard",
                            title: "Nenhum pagamento",
                            message: selectedTab == .pending
                                ? "Você não tem pagamentos pendentes."
                                : "Não há histórico de pagamentos."
                        )
                    } else {
                        List {
                            ForEach(filteredPayments, id: \.id) { payment in
                                Card(padding: 0) {
                                    PaymentRow(payment: payment)
                                }
                                    .contentShape(Rectangle())
                                    .listRowBackground(Color.clear)
                                    .listRowSeparator(.hidden)
                                    .listRowInsets(EdgeInsets(top: 5, leading: Spacing.page, bottom: 5, trailing: Spacing.page))
                                    .onTapGesture {
                                        viewModel.selectPayment(payment)
                                    }
                                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                        if payment.status == .pending || payment.status == .overdue {
                                            Button {
                                                viewModel.selectPaymentForProcessing(payment)
                                            } label: {
                                                Label("Simular pagamento", systemImage: "creditcard")
                                            }
                                            .tint(.brandGreen)
                                        }
                                    }
                            }
                        }
                        .listStyle(.plain)
                        .scrollContentBackground(.hidden)
                        .background(Color.background)
                    }
                }
            }
            .navigationTitle("Pagamentos")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                if showsCloseButton {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button("Fechar") { dismiss() }
                            .accessibilityIdentifier("feature.close")
                    }
                }
            }
            .task {
                await viewModel.loadPayments()
            }
            .refreshable {
                await viewModel.loadPayments()
            }
            .sheet(item: $viewModel.selectedPayment) { payment in
                PaymentDetailView(payment: payment)
            }
            .sheet(isPresented: $viewModel.showingPaymentSheet) {
                if let payment = viewModel.paymentToProcess {
                    PaymentMethodSheet(payment: payment) { method in
                        await viewModel.processPayment(payment, method: method)
                    }
                }
            }
        }
        .appPageBackground()
    }

    private var balanceCard: some View {
        Card {
            VStack(spacing: Spacing.md) {
                HStack {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Saldo devedor")
                            .font(.caption)
                            .foregroundColor(.secondaryText)

                        Text(Formatter.shared.formatCurrency(viewModel.getOutstandingBalance()))
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.text)
                    }

                    Spacer()

                    Image(systemName: "creditcard.fill")
                        .foregroundColor(.brandBlue)
                        .font(.title2)
                }

                Divider()

                HStack(spacing: Spacing.lg) {
                    BalanceItem(
                        title: "Pendentes",
                        value: "\(viewModel.getPendingCount())",
                        color: .brandOrange
                    )

                    BalanceItem(
                        title: "Atrasados",
                        value: "\(viewModel.getOverdueCount())",
                        color: .brandRed
                    )
                }
            }
        }
        .padding(.horizontal, Spacing.md)
        .padding(.top, Spacing.sm)
    }

    private var filteredPayments: [Payment] {
        switch selectedTab {
        case .pending:
            return viewModel.payments.filter { $0.status == .pending || $0.status == .overdue }
                .sorted { $0.dueDate < $1.dueDate }
        case .history:
            return viewModel.payments.filter { $0.status == .paid || $0.status == .cancelled }
                .sorted { ($0.paidDate ?? $0.dueDate) > ($1.paidDate ?? $1.dueDate) }
        }
    }
}

// MARK: - Balance Item
struct BalanceItem: View {
    let title: String
    let value: String
    let color: Color

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(title)
                .font(.caption)
                .foregroundColor(.secondaryText)

            Text(value)
                .font(.headline)
                .foregroundColor(color)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}

// MARK: - Payment Row
struct PaymentRow: View {
    let payment: Payment

    var body: some View {
        HStack(spacing: Spacing.md) {
            // Icon
            ZStack {
                Circle()
                    .fill(statusColor.opacity(0.15))
                    .frame(width: 50, height: 50)

                Image(systemName: "creditcard.fill")
                    .foregroundColor(statusColor)
                    .font(.title3)
            }

            // Info
            VStack(alignment: .leading, spacing: 4) {
                Text(payment.referenceMonth)
                    .font(.headline)
                    .foregroundColor(.text)

                Text(Formatter.shared.formatCurrency(payment.amount))
                    .font(.caption)
                    .foregroundColor(.secondaryText)

                Text(Formatter.shared.formatDate(payment.dueDate))
                    .font(.caption)
                    .foregroundColor(.secondaryText)
            }

            Spacer()

            // Status
            StatusBadge(text: payment.status.displayName, color: statusBadgeColor)
        }
        .padding(.vertical, Spacing.sm)
    }

    private var statusColor: Color {
        switch payment.status {
        case .pending: return Color(red: 1.0, green: 0.58, blue: 0.0)
        case .paid: return Color(red: 0.2, green: 0.78, blue: 0.35)
        case .overdue: return Color(red: 1.0, green: 0.23, blue: 0.19)
        case .cancelled: return Color(red: 0.6, green: 0.6, blue: 0.6)
        }
    }

    private var statusBadgeColor: StatusBadge.StatusColor {
        switch payment.status {
        case .pending: return .warning
        case .paid: return .success
        case .overdue: return .error
        case .cancelled: return .neutral
        }
    }
}

// MARK: - Payment Detail View
struct PaymentDetailView: View {
    let payment: Payment
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Spacing.xl) {
                    // Header
                    VStack(spacing: Spacing.md) {
                        ZStack {
                            Circle()
                                .fill(statusColor.opacity(0.15))
                                .frame(width: 80, height: 80)

                            Image(systemName: "creditcard.fill")
                                .foregroundColor(statusColor)
                                .font(.largeTitle)
                        }

                        Text(payment.referenceMonth)
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.text)

                        Text(Formatter.shared.formatCurrency(payment.amount))
                            .font(.title3)
                            .foregroundColor(.text)

                        StatusBadge(text: payment.status.displayName, color: statusBadgeColor)
                    }

                    Divider()

                    // Details
                    VStack(spacing: Spacing.md) {
                        DetailRow(label: "Referência", value: payment.referenceMonth)
                        DetailRow(label: "Valor", value: Formatter.shared.formatCurrency(payment.amount))
                        DetailRow(label: "Vencimento", value: Formatter.shared.formatDate(payment.dueDate))

                        if let paidDate = payment.paidDate {
                            DetailRow(label: "Pago em", value: Formatter.shared.formatDate(paidDate))
                        }

                        if let method = payment.paymentMethod {
                            DetailRow(label: "Método", value: method.displayName)
                        }
                    }

                    Spacer()
                }
                .padding(Spacing.md)
            }
            .navigationTitle("Detalhes")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Fechar") {
                        dismiss()
                    }
                }
            }
        }
    }

    private var statusColor: Color {
        switch payment.status {
        case .pending: return Color(red: 1.0, green: 0.58, blue: 0.0)
        case .paid: return Color(red: 0.2, green: 0.78, blue: 0.35)
        case .overdue: return Color(red: 1.0, green: 0.23, blue: 0.19)
        case .cancelled: return Color(red: 0.6, green: 0.6, blue: 0.6)
        }
    }

    private var statusBadgeColor: StatusBadge.StatusColor {
        switch payment.status {
        case .pending: return .warning
        case .paid: return .success
        case .overdue: return .error
        case .cancelled: return .neutral
        }
    }
}

// MARK: - Payment Method Sheet
struct PaymentMethodSheet: View {
    let payment: Payment
    let onMethodSelected: (PaymentMethod) async -> Bool
    @Environment(\.dismiss) private var dismiss
    @State private var isProcessing = false
    @State private var showingConfirmation = false
    @State private var paymentError: String?

    var body: some View {
        NavigationStack {
            VStack(spacing: Spacing.xl) {
                // Header
                VStack(spacing: Spacing.md) {
                    Image(systemName: "creditcard.fill")
                        .font(.system(size: 64))
                        .foregroundColor(.brandBlue)

                    Text("Simular pagamento")
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.text)

                    Text(Formatter.shared.formatCurrency(payment.amount))
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.brandBlue)

                    Text("Nenhuma cobrança real será realizada.")
                        .font(.footnote)
                        .foregroundColor(.secondaryText)
                        .multilineTextAlignment(.center)
                }

                Divider()

                // Payment methods
                VStack(spacing: Spacing.md) {
                    PaymentMethodButton(
                        icon: "qrcode",
                        title: "Pix",
                        description: "Simulação de Pix",
                        color: .brandGreen
                    ) {
                        processPayment(.pix)
                    }
                    .disabled(isProcessing)

                    PaymentMethodButton(
                        icon: "creditcard",
                        title: "Cartão de crédito",
                        description: "Simulação de cartão",
                        color: .brandBlue
                    ) {
                        processPayment(.creditCard)
                    }
                    .disabled(isProcessing)

                    PaymentMethodButton(
                        icon: "doc.text",
                        title: "Boleto",
                        description: "Simulação de boleto",
                        color: .brandOrange
                    ) {
                        processPayment(.bankSlip)
                    }
                    .disabled(isProcessing)
                }

                if isProcessing {
                    ProgressView("Registrando simulação...")
                }

                if let paymentError {
                    Text(paymentError)
                        .font(.footnote)
                        .foregroundColor(.brandRed)
                        .multilineTextAlignment(.center)
                        .accessibilityIdentifier("payment.error")
                }

                Spacer()
            }
            .padding(Spacing.md)
            .navigationTitle("Método de pagamento")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancelar") {
                        dismiss()
                    }
                }
            }
            .alert("Pagamento simulado", isPresented: $showingConfirmation) {
                Button("Concluir") { dismiss() }
            } message: {
                Text("O status foi atualizado apenas nesta demonstração. Nenhuma cobrança foi realizada.")
            }
        }
    }

    private func processPayment(_ method: PaymentMethod) {
        isProcessing = true
        paymentError = nil
        Task { @MainActor in
            let succeeded = await onMethodSelected(method)
            isProcessing = false
            if succeeded {
                showingConfirmation = true
            } else {
                paymentError = "Não foi possível registrar a simulação. Tente novamente."
            }
        }
    }
}

// MARK: - Payment Method Button
struct PaymentMethodButton: View {
    let icon: String
    let title: String
    let description: String
    let color: Color
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: Spacing.md) {
                ZStack {
                    Circle()
                        .fill(color.opacity(0.15))
                        .frame(width: 50, height: 50)

                    Image(systemName: icon)
                        .foregroundColor(color)
                        .font(.title2)
                }

                VStack(alignment: .leading, spacing: 4) {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(.text)

                    Text(description)
                        .font(.caption)
                        .foregroundColor(.secondaryText)
                }

                Spacer()

                Image(systemName: "chevron.right")
                    .foregroundColor(.secondaryText)
            }
            .padding()
            .background(Color.secondaryBackground)
            .cornerRadius(CornerRadius.md)
        }
    }
}

#Preview {
    NavigationStack {
        PaymentsView()
    }
}
