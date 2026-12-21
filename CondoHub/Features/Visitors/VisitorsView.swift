//
//  VisitorsView.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import SwiftUI

struct VisitorsView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel: VisitorsViewModel
    @State private var selectedTab: VisitorTab = .upcoming
    private let showsCloseButton: Bool

    enum VisitorTab: String, CaseIterable {
        case upcoming = "Próximos"
        case history = "Histórico"
    }

    init(viewModel: VisitorsViewModel? = nil, showsCloseButton: Bool = false) {
        self.showsCloseButton = showsCloseButton
        if let viewModel = viewModel {
            self._viewModel = StateObject(wrappedValue: viewModel)
        } else {
            let container = DependencyContainer.shared
            self._viewModel = StateObject(wrappedValue: VisitorsViewModel(
                visitorRepository: container.visitorRepository,
                visitorsUseCase: container.visitorsUseCase
            ))
        }
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Tab selector
                FilterTabs(
                    title: "Visitantes",
                    options: VisitorTab.allCases,
                    selection: $selectedTab,
                    label: { $0.rawValue }
                )
                .padding(.horizontal, Spacing.page)
                .padding(.top, Spacing.sm)

                // Content
                Group {
                    if viewModel.isLoading {
                        LoadingView(message: "Carregando visitantes...")
                    } else if let error = viewModel.error {
                        ErrorView(
                            error: error,
                            onRetry: {
                                Task { await viewModel.loadVisitors() }
                            }
                        )
                    } else if filteredVisitors.isEmpty {
                        EmptyState(
                            imageName: "person.2",
                            title: "Nenhum visitante",
                            message: selectedTab == .upcoming
                                ? "Você não tem visitantes agendados."
                                : "Não há histórico de visitantes."
                        )
                    } else {
                        List {
                            ForEach(filteredVisitors, id: \.id) { visitor in
                                Card(padding: 0) {
                                    VisitorRow(visitor: visitor)
                                }
                                    .contentShape(Rectangle())
                                    .listRowBackground(Color.clear)
                                    .listRowSeparator(.hidden)
                                    .listRowInsets(EdgeInsets(top: 5, leading: Spacing.page, bottom: 5, trailing: Spacing.page))
                                    .onTapGesture {
                                        viewModel.selectVisitor(visitor)
                                    }
                                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                        if visitor.status == .pending || visitor.status == .active {
                                            Button(role: .destructive) {
                                                viewModel.visitorToDelete = visitor
                                                viewModel.showingDeleteAlert = true
                                            } label: {
                                                Label("Cancelar", systemImage: "xmark")
                                            }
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
            .navigationTitle("Visitantes")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                if showsCloseButton {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button("Fechar") { dismiss() }
                            .accessibilityIdentifier("feature.close")
                    }
                }
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        viewModel.showingAddVisitor = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Adicionar visitante")
                    .accessibilityIdentifier("visitors.add")
                }
            }
            .task {
                await viewModel.loadVisitors()
            }
            .refreshable {
                await viewModel.loadVisitors()
            }
            .sheet(item: $viewModel.selectedVisitor) { visitor in
                VisitorDetailView(visitor: visitor)
            }
            .sheet(isPresented: $viewModel.showingAddVisitor) {
                AddVisitorView { newVisitor in
                    await viewModel.addVisitor(newVisitor)
                }
            }
            .alert("Cancelar visitante", isPresented: $viewModel.showingDeleteAlert) {
                Button("Cancelar", role: .cancel) { }
                Button("Confirmar", role: .destructive) {
                    Task {
                        await viewModel.cancelVisitor(viewModel.visitorToDelete)
                    }
                }
            } message: {
                Text("Tem certeza que deseja cancelar este visitante?")
            }
        }
        .appPageBackground()
    }

    private var filteredVisitors: [Visitor] {
        let now = Date()
        switch selectedTab {
        case .upcoming:
            return viewModel.visitors.filter { $0.arrivalDate >= now && $0.status != .cancelled }
                .sorted { $0.arrivalDate < $1.arrivalDate }
        case .history:
            return viewModel.visitors.filter { $0.arrivalDate < now || $0.status == .cancelled }
                .sorted { $0.arrivalDate > $1.arrivalDate }
        }
    }
}

// MARK: - Visitor Row
struct VisitorRow: View {
    let visitor: Visitor

    var body: some View {
        let visitorColor: Color = visitor.visitorType == .service ? Color(red: 1.0, green: 0.58, blue: 0.0) : Color(red: 0.0, green: 0.48, blue: 0.96)

        HStack(spacing: Spacing.md) {
            // Avatar
            Circle()
                .fill(visitorColor.opacity(0.15))
                .frame(width: 50, height: 50)
                .overlay(
                    Image(systemName: visitor.visitorType.iconName)
                        .foregroundColor(visitorColor)
                        .font(.title3)
                )

            // Info
            VStack(alignment: .leading, spacing: 4) {
                Text(visitor.name)
                    .font(.headline)
                    .foregroundColor(.text)

                Text(visitor.visitorType.displayName)
                    .font(.caption)
                    .foregroundColor(.secondaryText)

                Text(Formatter.shared.formatDateTime(visitor.arrivalDate))
                    .font(.caption)
                    .foregroundColor(.secondaryText)
            }

            Spacer()

            // Status
            StatusBadge(text: visitor.status.displayName, color: statusColor)
        }
        .padding(.vertical, Spacing.sm)
    }

    private var statusColor: StatusBadge.StatusColor {
        switch visitor.status {
        case .pending: return .warning
        case .active: return .success
        case .completed: return .neutral
        case .cancelled: return .neutral
        }
    }
}

// MARK: - Visitor Detail View
struct VisitorDetailView: View {
    let visitor: Visitor
    @Environment(\.dismiss) private var dismiss
    @State private var isCopyingCode = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: Spacing.xl) {
                    // Header
                    VStack(spacing: Spacing.md) {
                        let visitorColor: Color = visitor.visitorType == .service ? Color(red: 1.0, green: 0.58, blue: 0.0) : Color(red: 0.0, green: 0.48, blue: 0.96)

                        Circle()
                            .fill(visitorColor.opacity(0.15))
                            .frame(width: 80, height: 80)
                            .overlay(
                                Image(systemName: visitor.visitorType.iconName)
                                    .foregroundColor(visitorColor)
                                    .font(.largeTitle)
                            )

                        Text(visitor.name)
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.text)

                        StatusBadge(text: visitor.status.displayName, color: statusColor)
                    }

                    Divider()

                    // Access Code
                    Card {
                        VStack(spacing: Spacing.md) {
                            Text("Código de acesso")
                                .font(.headline)
                                .foregroundColor(.text)

                            Text(visitor.accessCode.isEmpty ? "Gerado na chegada" : visitor.accessCode)
                                .font(.system(.title, design: .monospaced))
                                .fontWeight(.bold)
                                .foregroundColor(Color(red: 0.0, green: 0.48, blue: 0.96))
                                .padding(.vertical, Spacing.md)

                            if !visitor.accessCode.isEmpty {
                                Button {
                                    copyAccessCode()
                                } label: {
                                    HStack {
                                        Image(systemName: isCopyingCode ? "checkmark" : "doc.on.doc")
                                        Text(isCopyingCode ? "Copiado!" : "Copiar código")
                                    }
                                    .font(.caption)
                                    .foregroundColor(Color(red: 0.0, green: 0.48, blue: 0.96))
                                }
                            }
                        }
                    }

                    // Details
                    VStack(spacing: Spacing.md) {
                        DetailRow(label: "Tipo", value: visitor.visitorType.displayName)
                        DetailRow(label: "Telefone", value: visitor.phone)
                        DetailRow(label: "Data de chegada", value: Formatter.shared.formatDateTime(visitor.arrivalDate))
                        DetailRow(label: "Data de expiração", value: Formatter.shared.formatDateTime(visitor.expirationDate))

                        if let vehicle = visitor.vehicle {
                            DetailRow(label: "Veículo", value: vehicle)
                        }

                        if let notes = visitor.notes {
                            DetailRow(label: "Observações", value: notes)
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

    private var statusColor: StatusBadge.StatusColor {
        switch visitor.status {
        case .pending: return .warning
        case .active: return .success
        case .completed: return .neutral
        case .cancelled: return .neutral
        }
    }

    private func copyAccessCode() {
        UIPasteboard.general.string = visitor.accessCode
        isCopyingCode = true
        DispatchQueue.main.asyncAfter(deadline: .now() + 2) {
            isCopyingCode = false
        }
    }
}

// MARK: - Detail Row
struct DetailRow: View {
    let label: String
    let value: String

    var body: some View {
        HStack {
            Text(label)
                .font(.caption)
                .foregroundColor(.secondaryText)
                .frame(width: 100, alignment: .leading)

            Text(value)
                .font(.body)
                .foregroundColor(.text)

            Spacer()
        }
    }
}

// MARK: - Add Visitor View
struct AddVisitorView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var name = ""
    @State private var phone = ""
    @State private var arrivalDate = Calendar.current.date(byAdding: .hour, value: 1, to: Date()) ?? Date()
    @State private var durationHours = 2
    @State private var vehicle = ""
    @State private var visitorType: VisitorType = .guest
    @State private var notes = ""
    @State private var isSaving = false
    @State private var savedVisitor: Visitor?
    @State private var saveError: String?
    @State private var isCodeCopied = false
    @State private var selectedApartment: Apartment?

    let onSave: (Visitor) async -> Visitor?

    var body: some View {
        NavigationStack {
            Group {
                if let savedVisitor {
                    visitorConfirmation(savedVisitor)
                } else {
                    visitorForm
                }
            }
            .navigationTitle(savedVisitor == nil ? "Novo visitante" : "Convite criado")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if savedVisitor == nil {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button("Cancelar") {
                            dismiss()
                        }
                    }

                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Salvar") {
                            saveVisitor()
                        }
                        .disabled(!canSave)
                        .accessibilityIdentifier("visitor.save")
                    }
                }
            }
        }
    }

    private var visitorForm: some View {
        Form {
            if StaffRoleHelper.requiresApartmentSelection {
                ApartmentPickerSection(selectedApartment: $selectedApartment)
            }
            Section {
                TextField("Nome completo", text: $name)
                    .textContentType(.name)
                    .accessibilityIdentifier("visitor.name")

                TextField("Telefone", text: $phone)
                    .keyboardType(.phonePad)
                    .textContentType(.telephoneNumber)
                    .accessibilityIdentifier("visitor.phone")
            } header: {
                Text("Informações básicas")
            }

            Section {
                Picker("Tipo de visitante", selection: $visitorType) {
                    ForEach(VisitorType.allCases, id: \.self) { type in
                        Text(type.displayName).tag(type)
                    }
                }
            } header: {
                Text("Tipo")
            }

            Section {
                DatePicker(
                    "Data de chegada",
                    selection: $arrivalDate,
                    in: Date()...,
                    displayedComponents: [.date, .hourAndMinute]
                )

                Picker("Duração", selection: $durationHours) {
                    ForEach([1, 2, 4, 8, 12, 24], id: \.self) { hours in
                        Text("\(hours) hora\(hours > 1 ? "s" : "")").tag(hours)
                    }
                }
            } header: {
                Text("Horário")
            }

            Section {
                TextField("Placa do veículo (opcional)", text: $vehicle)
                    .autocapitalization(.allCharacters)
            } header: {
                Text("Veículo")
            }

            Section {
                TextField("Observações (opcional)", text: $notes, axis: .vertical)
                    .lineLimit(3...6)
            } header: {
                Text("Outros")
            }

            if let saveError {
                Section {
                    Text(saveError)
                        .foregroundColor(.brandRed)
                }
            }
        }
    }

    private func visitorConfirmation(_ visitor: Visitor) -> some View {
        VStack(spacing: Spacing.lg) {
            Image(systemName: "checkmark.seal.fill")
                .font(.system(size: 52))
                .foregroundColor(.brandGreen)
                .accessibilityHidden(true)

            Text("Convite criado")
                .font(.title2)
                .fontWeight(.bold)

            Text(visitor.name)
                .font(.headline)
                .foregroundColor(.secondaryText)

            Card {
                VStack(spacing: Spacing.md) {
                    Text("Código demonstrativo")
                        .font(.caption)
                        .foregroundColor(.secondaryText)

                    Text(visitor.accessCode)
                        .font(.system(.largeTitle, design: .monospaced))
                        .fontWeight(.bold)
                        .accessibilityLabel("Código de demonstração \(visitor.accessCode)")
                        .accessibilityIdentifier("visitor.accessCode")

                    Button {
                        UIPasteboard.general.string = visitor.accessCode
                        isCodeCopied = true
                    } label: {
                        Label(
                            isCodeCopied ? "Código copiado" : "Copiar código",
                            systemImage: isCodeCopied ? "checkmark" : "doc.on.doc"
                        )
                    }
                    .accessibilityHint("Copia o código demonstrativo para a área de transferência")

                    ShareLink(item: visitor.accessCode) {
                        Label("Compartilhar código", systemImage: "square.and.arrow.up")
                    }
                }
                .frame(maxWidth: .infinity)
            }

            Text("Este código é apenas uma demonstração e não libera o acesso real ao condomínio.")
                .font(.footnote)
                .foregroundColor(.secondaryText)
                .multilineTextAlignment(.center)

            PrimaryButton(title: "Concluir", action: { dismiss() })
                .accessibilityIdentifier("visitor.done")
        }
        .padding(Spacing.lg)
    }

    private var canSave: Bool {
        !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
        phone.filter { $0.isNumber }.count >= 10 &&
        arrivalDate >= Date() &&
        (!StaffRoleHelper.requiresApartmentSelection || selectedApartment != nil) &&
        !isSaving
    }

    private func saveVisitor() {
        guard canSave else { return }
        isSaving = true
        saveError = nil

        let expirationDate = Calendar.current.date(byAdding: .hour, value: durationHours, to: arrivalDate) ?? arrivalDate

        let visitor = Visitor(
            name: name.trimmingCharacters(in: .whitespacesAndNewlines),
            phone: phone.trimmingCharacters(in: .whitespacesAndNewlines),
            arrivalDate: arrivalDate,
            expirationDate: expirationDate,
            vehicle: vehicle.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : vehicle,
            accessCode: "",
            status: .pending,
            visitorType: visitorType,
            notes: notes.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : notes
        )

        Task { @MainActor in
            if let addedVisitor = await onSave(visitor) {
                savedVisitor = addedVisitor
            } else {
                saveError = "Não foi possível criar o convite. Tente novamente."
            }
            isSaving = false
        }
    }
}

// MARK: - Extensions
extension VisitorType {
    var iconName: String {
        switch self {
        case .guest: return "person.fill"
        case .delivery: return "cube.box.fill"
        case .service: return "wrench.fill"
        case .family: return "heart.fill"
        }
    }
}

#Preview {
    NavigationStack {
        VisitorsView()
    }
}
