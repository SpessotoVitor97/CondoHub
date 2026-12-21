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

                if isUsingMockData {
                    Text("Demonstração: nenhum pagamento será processado de verdade.")
                        .font(.footnote)
                        .foregroundColor(.secondaryText)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, Spacing.md)
                        .padding(.top, Spacing.xs)
                } else if !canMarkAsPaid {
                    Text("Inicie o pagamento pelo provedor; o status será atualizado após a confirmação.")
                        .font(.footnote)
                        .foregroundColor(.secondaryText)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal, Spacing.md)
                        .padding(.top, Spacing.xs)
                }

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
                                                Label(
                                                    isUsingMockData
                                                        ? "Simular pagamento"
                                                        : (canMarkAsPaid ? "Marcar como pago" : "Pagar"),
                                                    systemImage: "creditcard"
                                                )
                                            }
                                            .tint(canMarkAsPaid ? .brandGreen : .brandBlue)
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
                PaymentDetailView(
                    payment: payment,
                    onStartPayment: (payment.status == .pending || payment.status == .overdue) ? {
                        viewModel.selectedPayment = nil
                        viewModel.selectPaymentForProcessing(payment)
                    } : nil,
                    actionButtonTitle: isUsingMockData
                        ? "Simular pagamento"
                        : (canMarkAsPaid ? "Marcar como pago" : "Pagar com provedor")
                )
            }
            .sheet(isPresented: $viewModel.showingPaymentSheet) {
                if let payment = viewModel.paymentToProcess {
                    PaymentMethodSheet(
                        payment: payment,
                        mode: isUsingMockData
                            ? .mockSimulation
                            : (canMarkAsPaid ? .staffMarkPaid : .residentProviderFlow)
                    ) { method in
                        if !canMarkAsPaid && !isUsingMockData {
                            return false
                        }
                        return await viewModel.processPayment(payment, method: method)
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

    private var isUsingMockData: Bool {
        DependencyContainer.shared.isUsingMockData
    }

    private var canMarkAsPaid: Bool {
        guard !isUsingMockData else { return true }
        let role = DependencyContainer.shared.authService.currentUser?.role
        return role == .staff || role == .administrator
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
    var onStartPayment: (() -> Void)? = nil
    var actionButtonTitle: String = "Pagar com provedor"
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

                    if let onStartPayment {
                        PrimaryButton(title: actionButtonTitle) {
                            onStartPayment()
                        }
                        .accessibilityIdentifier("payment.startProviderFlow")
                    }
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
    enum Mode {
        case mockSimulation
        case residentProviderFlow
        case staffMarkPaid
    }

    let payment: Payment
    var mode: Mode = .mockSimulation
    let onMethodSelected: (PaymentMethod) async -> Bool
    @Environment(\.dismiss) private var dismiss
    @State private var isProcessing = false
    @State private var showingConfirmation = false
    @State private var selectedMethod: PaymentMethod?
    @State private var paymentError: String?

    var body: some View {
        NavigationStack {
            VStack(spacing: Spacing.xl) {
                // Header
                VStack(spacing: Spacing.md) {
                    Image(systemName: "creditcard.fill")
                        .font(.system(size: 64))
                        .foregroundColor(.brandBlue)

                    Text(sheetHeadline)
                        .font(.title2)
                        .fontWeight(.bold)
                        .foregroundColor(.text)

                    Text(Formatter.shared.formatCurrency(payment.amount))
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.brandBlue)

                    Text(sheetSubtitle)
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
                        description: methodDescription(for: .pix),
                        color: .brandGreen
                    ) {
                        processPayment(.pix)
                    }
                    .disabled(isProcessing)

                    PaymentMethodButton(
                        icon: "creditcard",
                        title: "Cartão de crédito",
                        description: methodDescription(for: .creditCard),
                        color: .brandBlue
                    ) {
                        processPayment(.creditCard)
                    }
                    .disabled(isProcessing)

                    PaymentMethodButton(
                        icon: "doc.text",
                        title: "Boleto",
                        description: methodDescription(for: .bankSlip),
                        color: .brandOrange
                    ) {
                        processPayment(.bankSlip)
                    }
                    .disabled(isProcessing)
                }

                if isProcessing {
                    ProgressView(processingLabel)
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
            .alert(confirmationTitle, isPresented: $showingConfirmation) {
                Button("Concluir") { dismiss() }
            } message: {
                Text(confirmationMessage)
            }
        }
    }

    private var sheetHeadline: String {
        switch mode {
        case .mockSimulation: return "Simular pagamento"
        case .residentProviderFlow: return "Pagar com provedor"
        case .staffMarkPaid: return "Registrar pagamento"
        }
    }

    private var sheetSubtitle: String {
        switch mode {
        case .mockSimulation:
            return "Nenhuma cobrança real será realizada."
        case .residentProviderFlow:
            return "Escolha o método para iniciar o pagamento no provedor. O status será atualizado automaticamente após a confirmação."
        case .staffMarkPaid:
            return "Selecione o método recebido para marcar esta cobrança como paga."
        }
    }

    private var processingLabel: String {
        switch mode {
        case .mockSimulation: return "Registrando simulação..."
        case .residentProviderFlow: return "Iniciando fluxo do provedor..."
        case .staffMarkPaid: return "Registrando pagamento..."
        }
    }

    private var confirmationTitle: String {
        switch mode {
        case .mockSimulation: return "Pagamento simulado"
        case .residentProviderFlow: return "Fluxo de pagamento iniciado"
        case .staffMarkPaid: return "Pagamento registrado"
        }
    }

    private var confirmationMessage: String {
        switch mode {
        case .mockSimulation:
            return "O status foi atualizado apenas nesta demonstração. Nenhuma cobrança foi realizada."
        case .residentProviderFlow:
            let methodName = selectedMethod?.displayName ?? "provedor"
            return "Solicitação iniciada via \(methodName). A fatura permanece pendente até a confirmação do provedor de pagamento."
        case .staffMarkPaid:
            return "O pagamento foi marcado como pago no sistema."
        }
    }

    private func methodDescription(for method: PaymentMethod) -> String {
        switch mode {
        case .mockSimulation:
            switch method {
            case .pix: return "Simulação de Pix"
            case .creditCard: return "Simulação de cartão"
            case .bankSlip: return "Simulação de boleto"
            }
        case .residentProviderFlow:
            switch method {
            case .pix: return "Gerar cobrança Pix no provedor"
            case .creditCard: return "Pagar com cartão no provedor"
            case .bankSlip: return "Emitir boleto no provedor"
            }
        case .staffMarkPaid:
            switch method {
            case .pix: return "Confirmar recebimento via Pix"
            case .creditCard: return "Confirmar recebimento via cartão"
            case .bankSlip: return "Confirmar recebimento via boleto"
            }
        }
    }

    private func processPayment(_ method: PaymentMethod) {
        selectedMethod = method
        isProcessing = true
        paymentError = nil
        Task { @MainActor in
            let succeeded = await onMethodSelected(method)
            isProcessing = false
            if succeeded {
                showingConfirmation = true
            } else {
                switch mode {
                case .mockSimulation:
                    paymentError = "Não foi possível registrar a simulação. Tente novamente."
                case .residentProviderFlow:
                    paymentError = "O provedor de pagamento online ainda não está configurado neste ambiente. Nenhuma cobrança foi iniciada."
                case .staffMarkPaid:
                    paymentError = "Não foi possível registrar o pagamento. Tente novamente."
                }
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
