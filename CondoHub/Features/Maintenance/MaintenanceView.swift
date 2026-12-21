//
//  MaintenanceView.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import SwiftUI

struct MaintenanceView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel: MaintenanceViewModel
    @State private var selectedTab: MaintenanceTab = .active
    private let showsCloseButton: Bool
    
    enum MaintenanceTab: String, CaseIterable {
        case active = "Ativas"
        case history = "Histórico"
    }
    
    init(viewModel: MaintenanceViewModel? = nil, showsCloseButton: Bool = false) {
        self.showsCloseButton = showsCloseButton
        if let viewModel = viewModel {
            self._viewModel = StateObject(wrappedValue: viewModel)
        } else {
            let container = DependencyContainer.shared
            self._viewModel = StateObject(wrappedValue: MaintenanceViewModel(
                maintenanceRepository: container.maintenanceRepository,
                maintenanceUseCase: container.maintenanceUseCase
            ))
        }
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Tab selector
                FilterTabs(
                    title: "Manutenção",
                    options: MaintenanceTab.allCases,
                    selection: $selectedTab,
                    label: { $0.rawValue }
                )
                .padding(.horizontal, Spacing.page)
                .padding(.top, Spacing.sm)
                
                // Content
                Group {
                    if viewModel.isLoading {
                        LoadingView(message: "Carregando solicitações...")
                    } else if let error = viewModel.error {
                        ErrorView(
                            error: error,
                            onRetry: {
                                Task { await viewModel.loadRequests() }
                            }
                        )
                    } else if filteredRequests.isEmpty {
                        EmptyState(
                            imageName: "wrench",
                            title: "Nenhuma solicitação",
                            message: selectedTab == .active 
                                ? "Você não tem solicitações ativas." 
                                : "Não há histórico de manutenção."
                        )
                    } else {
                        List {
                            ForEach(filteredRequests, id: \.id) { request in
                                Card(padding: 0) {
                                    MaintenanceRow(request: request)
                                }
                                    .contentShape(Rectangle())
                                    .listRowBackground(Color.clear)
                                    .listRowSeparator(.hidden)
                                    .listRowInsets(EdgeInsets(top: 5, leading: Spacing.page, bottom: 5, trailing: Spacing.page))
                                    .onTapGesture {
                                        viewModel.selectRequest(request)
                                    }
                                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                        if request.status == .reported || request.status == .underReview {
                                            Button(role: .destructive) {
                                                viewModel.requestToDelete = request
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
            .navigationTitle("Manutenção")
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
                        viewModel.showingAddRequest = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .task {
                await viewModel.loadRequests()
            }
            .refreshable {
                await viewModel.loadRequests()
            }
            .sheet(item: $viewModel.selectedRequest) { request in
                MaintenanceDetailView(request: request)
            }
            .sheet(isPresented: $viewModel.showingAddRequest) {
                AddMaintenanceView { newRequest in
                    Task {
                        await viewModel.addRequest(newRequest)
                    }
                }
            }
            .alert("Cancelar solicitação", isPresented: $viewModel.showingDeleteAlert) {
                Button("Cancelar", role: .cancel) { }
                Button("Confirmar", role: .destructive) {
                    Task {
                        await viewModel.cancelRequest(viewModel.requestToDelete)
                    }
                }
            } message: {
                Text("Tem certeza que deseja cancelar esta solicitação?")
            }
        }
        .appPageBackground()
    }
    
    private var filteredRequests: [MaintenanceRequest] {
        switch selectedTab {
        case .active:
            return viewModel.requests.filter { $0.status != .completed && $0.status != .cancelled }
                .sorted { $0.createdAt > $1.createdAt }
        case .history:
            return viewModel.requests.filter { $0.status == .completed || $0.status == .cancelled }
                .sorted { $0.createdAt > $1.createdAt }
        }
    }
}

// MARK: - Maintenance Row
struct MaintenanceRow: View {
    let request: MaintenanceRequest
    
    var body: some View {
        HStack(spacing: Spacing.md) {
            // Icon
            ZStack {
                Circle()
                    .fill(statusColor.opacity(0.15))
                    .frame(width: 50, height: 50)
                
                Image(systemName: request.category.iconName)
                    .foregroundColor(statusColor)
                    .font(.title3)
            }
            
            // Info
            VStack(alignment: .leading, spacing: 4) {
                Text(request.title)
                    .font(.headline)
                    .foregroundColor(.text)
                
                Text(request.category.displayName)
                    .font(.caption)
                    .foregroundColor(.secondaryText)
                
                Text(Formatter.shared.formatRelativeDate(request.createdAt))
                    .font(.caption)
                    .foregroundColor(.secondaryText)
            }
            
            Spacer()
            
            // Status
            StatusBadge(text: request.status.displayName, color: statusBadgeColor)
        }
        .padding(.vertical, Spacing.sm)
    }
    
    private var statusColor: Color {
        switch request.status {
        case .reported: return Color(red: 1.0, green: 0.58, blue: 0.0)
        case .underReview: return Color(red: 0.0, green: 0.48, blue: 0.96)
        case .scheduled: return Color(red: 0.2, green: 0.78, blue: 0.35)
        case .inProgress: return Color(red: 0.0, green: 0.48, blue: 0.96)
        case .completed: return Color(red: 0.6, green: 0.6, blue: 0.6)
        case .cancelled: return Color(red: 0.6, green: 0.6, blue: 0.6)
        }
    }
    
    private var statusBadgeColor: StatusBadge.StatusColor {
        switch request.status {
        case .reported: return .warning
        case .underReview: return .info
        case .scheduled: return .success
        case .inProgress: return .info
        case .completed: return .neutral
        case .cancelled: return .neutral
        }
    }
}

// MARK: - Maintenance Detail View
struct MaintenanceDetailView: View {
    let request: MaintenanceRequest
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
                            
                            Image(systemName: request.category.iconName)
                                .foregroundColor(statusColor)
                                .font(.largeTitle)
                        }
                        
                        Text(request.title)
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.text)
                        
                        StatusBadge(text: request.status.displayName, color: statusBadgeColor)
                    }
                    
                    Divider()
                    
                    // Details
                    VStack(spacing: Spacing.md) {
                        DetailRow(label: "Categoria", value: request.category.displayName)
                        DetailRow(label: "Prioridade", value: request.priority.displayName)
                        DetailRow(label: "Solicitado em", value: Formatter.shared.formatDateTime(request.createdAt))
                        
                        if let scheduledAt = request.scheduledAt {
                            DetailRow(label: "Agendado para", value: Formatter.shared.formatDateTime(scheduledAt))
                        }
                    }
                    
                    Divider()
                    
                    // Description
                    VStack(alignment: .leading, spacing: Spacing.sm) {
                        Text("Descrição")
                            .font(.headline)
                            .foregroundColor(.text)
                        
                        Text(request.requestDescription)
                            .font(.body)
                            .foregroundColor(.text)
                    }
                    
                    // Staff comment
                    if let staffComment = request.staffComment {
                        VStack(alignment: .leading, spacing: Spacing.sm) {
                            Text("Comentário da equipe")
                                .font(.headline)
                                .foregroundColor(.text)
                            
                            Text(staffComment)
                                .font(.body)
                                .foregroundColor(.text)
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
        switch request.status {
        case .reported: return Color(red: 1.0, green: 0.58, blue: 0.0)
        case .underReview: return Color(red: 0.0, green: 0.48, blue: 0.96)
        case .scheduled: return Color(red: 0.2, green: 0.78, blue: 0.35)
        case .inProgress: return Color(red: 0.0, green: 0.48, blue: 0.96)
        case .completed: return Color(red: 0.6, green: 0.6, blue: 0.6)
        case .cancelled: return Color(red: 0.6, green: 0.6, blue: 0.6)
        }
    }
    
    private var statusBadgeColor: StatusBadge.StatusColor {
        switch request.status {
        case .reported: return .warning
        case .underReview: return .info
        case .scheduled: return .success
        case .inProgress: return .info
        case .completed: return .neutral
        case .cancelled: return .neutral
        }
    }
}

// MARK: - Add Maintenance View
struct AddMaintenanceView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var category: MaintenanceCategory = .plumbing
    @State private var title = ""
    @State private var requestDescription = ""
    @State private var priority: MaintenancePriority = .medium
    @State private var isSaving = false
    @State private var selectedApartment: Apartment?
    
    let onSave: (MaintenanceRequest) -> Void
    
    var body: some View {
        NavigationStack {
            Form {
                if StaffRoleHelper.requiresApartmentSelection {
                    ApartmentPickerSection(selectedApartment: $selectedApartment)
                }

                Section {
                    Picker("Categoria", selection: $category) {
                        ForEach(MaintenanceCategory.allCases, id: \.self) { cat in
                            Text(cat.displayName).tag(cat)
                        }
                    }
                    
                    TextField("Título", text: $title)
                    
                    Picker("Prioridade", selection: $priority) {
                        ForEach(MaintenancePriority.allCases, id: \.self) { pri in
                            Text(pri.displayName).tag(pri)
                        }
                    }
                } header: {
                    Text("Informações básicas")
                }
                
                Section {
                    TextField("Descrição detalhada", text: $requestDescription, axis: .vertical)
                        .lineLimit(3...6)
                } header: {
                    Text("Descrição")
                }
            }
            .navigationTitle("Nova solicitação")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancelar") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Salvar") {
                        saveRequest()
                    }
                    .disabled(
                        title.isEmpty ||
                        requestDescription.isEmpty ||
                        isSaving ||
                        (StaffRoleHelper.requiresApartmentSelection && selectedApartment == nil)
                    )
                }
            }
        }
    }
    
    private func saveRequest() {
        isSaving = true
        
        let request = MaintenanceRequest(
            category: category,
            title: title,
            requestDescription: requestDescription,
            priority: priority,
            createdAt: Date(),
            scheduledAt: nil,
            status: .reported,
            photos: [],
            staffComment: nil
        )
        
        onSave(request)
        dismiss()
    }
}

#Preview {
    NavigationStack {
        MaintenanceView()
    }
}
