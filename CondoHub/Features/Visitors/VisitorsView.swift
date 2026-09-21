//
//  VisitorsView.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import SwiftUI

struct VisitorsView: View {
    @StateObject private var viewModel: VisitorsViewModel
    @State private var selectedTab: VisitorTab = .upcoming
    
    enum VisitorTab: String, CaseIterable {
        case upcoming = "Próximos"
        case history = "Histórico"
    }
    
    init(viewModel: VisitorsViewModel? = nil) {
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
                Picker("Tab", selection: $selectedTab) {
                    ForEach(VisitorTab.allCases, id: \.self) { tab in
                        Text(tab.rawValue).tag(tab)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, Spacing.md)
                .padding(.top, Spacing.sm)
                
                // Content
                Group {
                    if viewModel.isLoading {
                        LoadingView(message: "Carregando visitantes...")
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
                                VisitorRow(visitor: visitor)
                                    .contentShape(Rectangle())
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
                    }
                }
            }
            .navigationTitle("Visitantes")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        viewModel.showingAddVisitor = true
                    } label: {
                        Image(systemName: "plus")
                    }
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
                    Task {
                        await viewModel.addVisitor(newVisitor)
                    }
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
    @State private var arrivalDate = Date()
    @State private var durationHours = 2
    @State private var vehicle = ""
    @State private var visitorType: VisitorType = .guest
    @State private var notes = ""
    @State private var isSaving = false
    
    let onSave: (Visitor) -> Void
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    TextField("Nome completo", text: $name)
                    TextField("Telefone", text: $phone)
                        .keyboardType(.phonePad)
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
                    DatePicker("Data de chegada", selection: $arrivalDate)
                    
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
            }
            .navigationTitle("Novo visitante")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancelar") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Salvar") {
                        saveVisitor()
                    }
                    .disabled(name.isEmpty || phone.isEmpty || isSaving)
                }
            }
        }
    }
    
    private func saveVisitor() {
        isSaving = true
        
        let expirationDate = Calendar.current.date(byAdding: .hour, value: durationHours, to: arrivalDate) ?? arrivalDate
        
        let visitor = Visitor(
            name: name,
            phone: phone,
            arrivalDate: arrivalDate,
            expirationDate: expirationDate,
            vehicle: vehicle.isEmpty ? nil : vehicle,
            accessCode: "",
            status: .pending,
            visitorType: visitorType,
            notes: notes.isEmpty ? nil : notes
        )
        
        Task {
            await onSave(visitor)
            await MainActor.run {
                dismiss()
            }
        }
    }
}

// MARK: - Extensions
extension VisitorType {
    var iconName: String {
        switch self {
        case .guest: return "person.fill"
        case .delivery: return "box.fill"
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
