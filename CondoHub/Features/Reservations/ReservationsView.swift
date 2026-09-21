//
//  ReservationsView.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import SwiftUI

struct ReservationsView: View {
    @StateObject private var viewModel: ReservationsViewModel
    @State private var selectedTab: ReservationTab = .upcoming
    
    enum ReservationTab: String, CaseIterable {
        case upcoming = "Próximas"
        case history = "Histórico"
    }
    
    init(viewModel: ReservationsViewModel? = nil) {
        if let viewModel = viewModel {
            self._viewModel = StateObject(wrappedValue: viewModel)
        } else {
            let container = DependencyContainer.shared
            self._viewModel = StateObject(wrappedValue: ReservationsViewModel(
                reservationRepository: container.reservationRepository,
                reservationsUseCase: container.reservationsUseCase
            ))
        }
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Tab selector
                Picker("Tab", selection: $selectedTab) {
                    ForEach(ReservationTab.allCases, id: \.self) { tab in
                        Text(tab.rawValue).tag(tab)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal, Spacing.md)
                .padding(.top, Spacing.sm)
                
                // Content
                Group {
                    if viewModel.isLoading {
                        LoadingView(message: "Carregando reservas...")
                    } else if filteredReservations.isEmpty {
                        EmptyState(
                            imageName: "calendar",
                            title: "Nenhuma reserva",
                            message: selectedTab == .upcoming 
                                ? "Você não tem reservas agendadas." 
                                : "Não há histórico de reservas."
                        )
                    } else {
                        List {
                            ForEach(filteredReservations, id: \.id) { reservation in
                                ReservationRow(reservation: reservation)
                                    .contentShape(Rectangle())
                                    .onTapGesture {
                                        viewModel.selectReservation(reservation)
                                    }
                                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                        if reservation.status == .pending || reservation.status == .confirmed {
                                            Button(role: .destructive) {
                                                viewModel.reservationToDelete = reservation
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
            .navigationTitle("Reservas")
            .navigationBarTitleDisplayMode(.large)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button {
                        viewModel.showingAddReservation = true
                    } label: {
                        Image(systemName: "plus")
                    }
                }
            }
            .task {
                await viewModel.loadReservations()
            }
            .refreshable {
                await viewModel.loadReservations()
            }
            .sheet(item: $viewModel.selectedReservation) { reservation in
                ReservationDetailView(reservation: reservation)
            }
            .sheet(isPresented: $viewModel.showingAddReservation) {
                AddReservationView { newReservation in
                    Task {
                        await viewModel.addReservation(newReservation)
                    }
                }
            }
            .alert("Cancelar reserva", isPresented: $viewModel.showingDeleteAlert) {
                Button("Cancelar", role: .cancel) { }
                Button("Confirmar", role: .destructive) {
                    Task {
                        await viewModel.cancelReservation(viewModel.reservationToDelete)
                    }
                }
            } message: {
                Text("Tem certeza que deseja cancelar esta reserva?")
            }
        }
    }
    
    private var filteredReservations: [Reservation] {
        let now = Date()
        switch selectedTab {
        case .upcoming:
            return viewModel.reservations.filter { $0.date >= now && $0.status != .cancelled }
                .sorted { $0.date < $1.date }
        case .history:
            return viewModel.reservations.filter { $0.date < now || $0.status == .cancelled }
                .sorted { $0.date > $1.date }
        }
    }
}

// MARK: - Reservation Row
struct ReservationRow: View {
    let reservation: Reservation
    
    var body: some View {
        HStack(spacing: Spacing.md) {
            // Icon
            ZStack {
                Circle()
                    .fill(statusColor.opacity(0.15))
                    .frame(width: 50, height: 50)
                
                Image(systemName: reservation.area.iconName)
                    .foregroundColor(statusColor)
                    .font(.title3)
            }
            
            // Info
            VStack(alignment: .leading, spacing: 4) {
                Text(reservation.area.displayName)
                    .font(.headline)
                    .foregroundColor(.text)
                
                Text(Formatter.shared.formatDate(reservation.date))
                    .font(.caption)
                    .foregroundColor(.secondaryText)
                
                Text("\(reservation.startTime) - \(reservation.endTime)")
                    .font(.caption)
                    .foregroundColor(.secondaryText)
            }
            
            Spacer()
            
            // Status
            StatusBadge(text: reservation.status.displayName, color: statusBadgeColor)
        }
        .padding(.vertical, Spacing.sm)
    }
    
    private var statusColor: Color {
        switch reservation.status {
        case .pending: return Color(red: 1.0, green: 0.58, blue: 0.0)
        case .confirmed: return Color(red: 0.2, green: 0.78, blue: 0.35)
        case .cancelled: return Color(red: 0.6, green: 0.6, blue: 0.6)
        case .completed: return Color(red: 0.6, green: 0.6, blue: 0.6)
        }
    }
    
    private var statusBadgeColor: StatusBadge.StatusColor {
        switch reservation.status {
        case .pending: return .warning
        case .confirmed: return .success
        case .cancelled: return .neutral
        case .completed: return .neutral
        }
    }
}

// MARK: - Reservation Detail View
struct ReservationDetailView: View {
    let reservation: Reservation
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
                            
                            Image(systemName: reservation.area.iconName)
                                .foregroundColor(statusColor)
                                .font(.largeTitle)
                        }
                        
                        Text(reservation.area.displayName)
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.text)
                        
                        StatusBadge(text: reservation.status.displayName, color: statusBadgeColor)
                    }
                    
                    Divider()
                    
                    // Details
                    VStack(spacing: Spacing.md) {
                        DetailRow(label: "Área", value: reservation.area.displayName)
                        DetailRow(label: "Data", value: Formatter.shared.formatDate(reservation.date))
                        DetailRow(label: "Horário", value: "\(reservation.startTime) - \(reservation.endTime)")
                        DetailRow(label: "Código", value: reservation.reservationCode)
                        DetailRow(label: "Taxa", value: Formatter.shared.formatCurrency(reservation.fee))
                    }
                    
                    Divider()
                    
                    // Area info
                    VStack(alignment: .leading, spacing: Spacing.sm) {
                        Text("Informações da área")
                            .font(.headline)
                            .foregroundColor(.text)
                        
                        VStack(alignment: .leading, spacing: 4) {
                            DetailRow(label: "Capacidade", value: "\(reservation.area.capacity) pessoas")
                            DetailRow(label: "Horário", value: reservation.area.openingHours)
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
        switch reservation.status {
        case .pending: return Color(red: 1.0, green: 0.58, blue: 0.0)
        case .confirmed: return Color(red: 0.2, green: 0.78, blue: 0.35)
        case .cancelled: return Color(red: 0.6, green: 0.6, blue: 0.6)
        case .completed: return Color(red: 0.6, green: 0.6, blue: 0.6)
        }
    }
    
    private var statusBadgeColor: StatusBadge.StatusColor {
        switch reservation.status {
        case .pending: return .warning
        case .confirmed: return .success
        case .cancelled: return .neutral
        case .completed: return .neutral
        }
    }
}

// MARK: - Add Reservation View
struct AddReservationView: View {
    @Environment(\.dismiss) private var dismiss
    @State private var area: ReservationArea = .partyRoom
    @State private var date = Date()
    @State private var startTime = "19:00"
    @State private var endTime = "23:00"
    @State private var isSaving = false
    
    let onSave: (Reservation) -> Void
    
    var body: some View {
        NavigationStack {
            Form {
                Section {
                    Picker("Área", selection: $area) {
                        ForEach(ReservationArea.allCases, id: \.self) { ar in
                            Text(ar.displayName).tag(ar)
                        }
                    }
                } header: {
                    Text("Informações básicas")
                }
                
                Section {
                    DatePicker("Data", selection: $date, displayedComponents: .date)
                    
                    Picker("Horário início", selection: $startTime) {
                        ForEach(timeOptions, id: \.self) { time in
                            Text(time).tag(time)
                        }
                    }
                    
                    Picker("Horário fim", selection: $endTime) {
                        ForEach(timeOptions, id: \.self) { time in
                            Text(time).tag(time)
                        }
                    }
                } header: {
                    Text("Horário")
                }
                
                Section {
                    VStack(alignment: .leading, spacing: Spacing.sm) {
                        Text("Taxa: \(Formatter.shared.formatCurrency(area.fee))")
                            .font(.caption)
                            .foregroundColor(.secondaryText)
                        
                        Text("Capacidade: \(area.capacity) pessoas")
                            .font(.caption)
                            .foregroundColor(.secondaryText)
                        
                        Text("Horário disponível: \(area.openingHours)")
                            .font(.caption)
                            .foregroundColor(.secondaryText)
                    }
                } header: {
                    Text("Informações da área")
                }
            }
            .navigationTitle("Nova reserva")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancelar") {
                        dismiss()
                    }
                }
                
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button("Salvar") {
                        saveReservation()
                    }
                    .disabled(isSaving)
                }
            }
        }
    }
    
    private var timeOptions: [String] {
        var options: [String] = []
        for hour in 6...23 {
            options.append(String(format: "%02d:00", hour))
            options.append(String(format: "%02d:30", hour))
        }
        return options
    }
    
    private func saveReservation() {
        isSaving = true
        
        let reservation = Reservation(
            area: area,
            date: date,
            startTime: startTime,
            endTime: endTime,
            status: .pending,
            reservationCode: "",
            fee: area.fee
        )
        
        Task {
            await MainActor.run {
                onSave(reservation)
                dismiss()
            }
        }
    }
}

#Preview {
    NavigationStack {
        ReservationsView()
    }
}
