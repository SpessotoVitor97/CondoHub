//
//  ReservationsView.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import SwiftUI

struct ReservationsView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel: ReservationsViewModel
    @State private var selectedTab: ReservationTab = .upcoming
    private let showsCloseButton: Bool

    enum ReservationTab: String, CaseIterable {
        case upcoming = "Próximas"
        case history = "Histórico"
    }

    init(viewModel: ReservationsViewModel? = nil, showsCloseButton: Bool = false) {
        self.showsCloseButton = showsCloseButton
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
                FilterTabs(
                    title: "Reservas",
                    options: ReservationTab.allCases,
                    selection: $selectedTab,
                    label: { $0.rawValue }
                )
                .padding(.horizontal, Spacing.page)
                .padding(.top, 0)
                .padding(.bottom, Spacing.sm)

                // Content
                ScrollView {
                    Group {
                        if viewModel.isLoading {
                            LoadingView(message: "Carregando reservas...")
                        } else if let error = viewModel.error {
                            ErrorView(
                                error: error,
                                onRetry: {
                                    Task { await viewModel.loadReservations() }
                                }
                            )
                        } else if filteredReservations.isEmpty {
                            if selectedTab == .upcoming {
                                EmptyState.noReservations {
                                    viewModel.showingAddReservation = true
                                }
                            } else {
                                EmptyState(
                                    imageName: "calendar",
                                    title: "Sem histórico",
                                    message: "Você ainda não fez nenhuma reserva.",
                                    color: .brandBlue
                                )
                            }
                        } else {
                            VStack(spacing: Spacing.sm) {
                                ForEach(filteredReservations, id: \.id) { reservation in
                                    Card(padding: Spacing.md) {
                                        VStack(spacing: Spacing.sm) {
                                            Button {
                                                viewModel.selectReservation(reservation)
                                            } label: {
                                                ReservationRow(reservation: reservation)
                                                    .contentShape(Rectangle())
                                            }
                                            .buttonStyle(.plain)
                                            .accessibilityIdentifier("reservations.row")

                                            if selectedTab == .upcoming {
                                                Button(role: .destructive) {
                                                    viewModel.reservationToDelete = reservation
                                                    viewModel.showingDeleteAlert = true
                                                } label: {
                                                    Label("Cancelar reserva", systemImage: "xmark")
                                                        .font(.subheadline.weight(.semibold))
                                                        .frame(maxWidth: .infinity, minHeight: 44)
                                                        .foregroundColor(.brandRed)
                                                        .background(Color.brandRed.opacity(0.09), in: RoundedRectangle(cornerRadius: CornerRadius.sm, style: .continuous))
                                                }
                                                .buttonStyle(.plain)
                                                .accessibilityIdentifier("reservations.cancel")
                                            }
                                        }
                                    }
                                }
                            }
                            .padding(.horizontal, Spacing.page)
                            .padding(.vertical, Spacing.sm)
                        }
                    }
                }
            }
            .navigationTitle("Reservas")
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
                        viewModel.showingAddReservation = true
                    } label: {
                        Image(systemName: "plus")
                    }
                    .accessibilityLabel("Adicionar reserva")
                    .accessibilityIdentifier("reservations.add")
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
                AddReservationView(
                    resolveTimeZone: viewModel.facilityTimeZone,
                    slotsForArea: { area, date in
                        viewModel.getAvailableTimeSlots(for: area, date: date)
                    },
                    bookedSlotsForArea: { area, date in
                        await viewModel.getBookedSlots(for: area, date: date)
                    },
                    checkAvailability: { area, date, startTime, endTime in
                        await viewModel.checkAvailability(
                            for: area,
                            date: date,
                            startTime: startTime,
                            endTime: endTime
                        )
                    },
                    onSave: { reservation in
                        await viewModel.addReservation(reservation)
                    }
                )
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
        .appPageBackground()
    }

    private var filteredReservations: [Reservation] {
        switch selectedTab {
        case .upcoming: return viewModel.getUpcomingReservations()
        case .history: return viewModel.getReservationHistory()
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

                Text(Formatter.shared.formatDate(reservation.date, timeZone: reservation.facilityTimeZone))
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
                        DetailRow(label: "Data", value: Formatter.shared.formatDate(reservation.date, timeZone: reservation.facilityTimeZone))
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
    @State private var date = DependencyContainer.shared.isUsingMockData
        ? (DependencyContainer.shared.demoSessionStore.reservations.first?.date ?? Date())
        : Date()
    @State private var startTime = "19:00"
    @State private var endTime = "23:00"
    @State private var isSaving = false
    @State private var isCheckingAvailability = false
    @State private var isAvailable: Bool?
    @State private var bookedSlots: [ReservationBookedSlot] = []
    @State private var saveError: String?
    @State private var savedReservation: Reservation?
    @State private var selectedApartment: Apartment?
    @State private var facilityTimeZone: TimeZone?

    let resolveTimeZone: () async -> TimeZone
    let slotsForArea: (ReservationArea, Date) -> [String]
    var bookedSlotsForArea: (ReservationArea, Date) async -> [ReservationBookedSlot] = { _, _ in [] }
    let checkAvailability: (ReservationArea, Date, String, String) async -> Bool
    let onSave: (Reservation) async -> Reservation?

    var body: some View {
        NavigationStack {
            Group {
                if let savedReservation {
                    reservationConfirmation(savedReservation)
                } else if facilityTimeZone != nil {
                    reservationForm
                } else {
                    LoadingView(message: "Carregando reservas...")
                }
            }
            .navigationTitle(navigationTitleText)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                if savedReservation == nil {
                    ToolbarItem(placement: .navigationBarLeading) {
                        Button("Cancelar") { dismiss() }
                    }
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button("Salvar") { saveReservation() }
                            .disabled(facilityTimeZone == nil || !canSave)
                            .accessibilityIdentifier("reservation.save")
                    }
                }
            }
            .task {
                facilityTimeZone = await resolveTimeZone()
                normalizeTimeSelection()
                await refreshAvailability()
            }
            .onChange(of: area) { _, _ in selectionChanged() }
            .onChange(of: date) { _, _ in selectionChanged() }
            .onChange(of: startTime) { _, _ in selectionChanged() }
            .onChange(of: endTime) { _, _ in selectionChanged() }
        }
    }

    private var reservationForm: some View {
        let calendar = ReservationSchedule.calendar(in: facilityTimeZone ?? .current)
        return Form {
            if StaffRoleHelper.requiresApartmentSelection {
                ApartmentPickerSection(selectedApartment: $selectedApartment)
            }
            Section {
                Picker("Área", selection: $area) {
                    ForEach(ReservationArea.allCases, id: \.self) { option in
                        Text(option.displayName).tag(option)
                    }
                }
            } header: {
                Text("Informações básicas")
            }

            Section {
                DatePicker(
                    "Data",
                    selection: $date,
                    in: calendar.startOfDay(for: Date())...,
                    displayedComponents: .date
                )
                .environment(\.calendar, calendar)
                .environment(\.timeZone, calendar.timeZone)
                .accessibilityIdentifier("reservation.date")

                if startTimeOptions.isEmpty {
                    Text("Não há horários disponíveis para esta área.")
                        .foregroundColor(.secondaryText)
                } else {
                    Picker("Horário início", selection: $startTime) {
                        ForEach(startTimeOptions, id: \.self) { time in
                            Text(time).tag(time)
                        }
                    }
                    .accessibilityIdentifier("reservation.startTime")
                    Picker("Horário fim", selection: $endTime) {
                        ForEach(endTimeOptions, id: \.self) { time in
                            Text(time).tag(time)
                        }
                    }
                    .accessibilityIdentifier("reservation.endTime")
                }
            } header: {
                Text("Horário")
            }

            Section {
                if isCheckingAvailability {
                    ProgressView("Verificando horário...")
                } else if isAvailable == true {
                    Label("Horário disponível", systemImage: "checkmark.circle.fill")
                        .foregroundColor(.brandGreen)
                } else if isAvailable == false {
                    Label("Horário indisponível", systemImage: "xmark.circle.fill")
                        .foregroundColor(.brandRed)
                        .accessibilityIdentifier("reservation.availability")
                }

                if !bookedSlots.isEmpty {
                    VStack(alignment: .leading, spacing: 4) {
                        Text("Horários ocupados nesta data")
                            .font(.caption)
                            .fontWeight(.semibold)
                            .foregroundColor(.secondaryText)
                        ForEach(bookedSlots, id: \.self) { slot in
                            Label("\(slot.startTime) – \(slot.endTime) · Ocupado", systemImage: "clock.badge.xmark")
                                .font(.caption)
                                .foregroundColor(.secondaryText)
                        }
                    }
                    .padding(.vertical, 2)
                    .accessibilityIdentifier("reservation.bookedSlots")
                }

                Text("Taxa: \(Formatter.shared.formatCurrency(area.fee))")
                    .font(.caption)
                    .foregroundColor(.secondaryText)
                Text("Capacidade: \(area.capacity) pessoas")
                    .font(.caption)
                    .foregroundColor(.secondaryText)
                Text("Horário da área: \(area.openingHours)")
                    .font(.caption)
                    .foregroundColor(.secondaryText)

                if let saveError {
                    Text(saveError)
                        .font(.footnote)
                        .foregroundColor(.brandRed)
                }
            } header: {
                Text("Disponibilidade")
            }
        }
    }

    private var navigationTitleText: String {
        guard let savedReservation else { return "Nova reserva" }
        return savedReservation.status == .confirmed ? "Reserva confirmada" : "Reserva pendente"
    }

    private func reservationConfirmation(_ reservation: Reservation) -> some View {
        let isConfirmed = reservation.status == .confirmed
        return VStack(spacing: Spacing.lg) {
            Image(systemName: isConfirmed ? "checkmark.seal.fill" : "clock.badge.questionmark.fill")
                .font(.system(size: 52))
                .foregroundColor(isConfirmed ? .brandGreen : .brandOrange)
                .accessibilityHidden(true)
            Text(reservation.area.displayName)
                .font(.title2)
                .fontWeight(.bold)
            Text("\(Formatter.shared.formatDate(reservation.date, timeZone: reservation.facilityTimeZone)) · \(reservation.startTime)–\(reservation.endTime)")
                .font(.subheadline)
                .foregroundColor(.secondaryText)
                .multilineTextAlignment(.center)
            Card {
                VStack(spacing: Spacing.sm) {
                    Text(DependencyContainer.shared.isUsingMockData ? "Código demonstrativo" : "Código da reserva")
                        .font(.caption)
                        .foregroundColor(.secondaryText)
                    Text(reservation.reservationCode)
                        .font(.system(.title3, design: .monospaced))
                        .fontWeight(.bold)
                        .accessibilityIdentifier("reservation.code")
                }
                .frame(maxWidth: .infinity)
            }
            Text(confirmationFootnote(for: reservation))
                .font(.footnote)
                .foregroundColor(.secondaryText)
                .multilineTextAlignment(.center)
            PrimaryButton(title: "Concluir", action: { dismiss() })
        }
        .padding(Spacing.lg)
    }

    private func confirmationFootnote(for reservation: Reservation) -> String {
        if DependencyContainer.shared.isUsingMockData {
            return "Esta confirmação é apenas uma demonstração."
        }
        return reservation.status == .confirmed
            ? "Sua reserva está confirmada."
            : "Reserva pendente de confirmação pela administração."
    }

    private var startTimeOptions: [String] {
        slotsForArea(area, date)
    }

    private var endTimeOptions: [String] {
        let closingTime = area.openingHours
            .split(separator: "-")
            .last?
            .trimmingCharacters(in: .whitespaces)
        return Array(Set(startTimeOptions.filter { $0 > startTime } + [closingTime].compactMap { $0 }))
            .sorted()
    }

    private var canSave: Bool {
        !isSaving && !isCheckingAvailability &&
        isAvailable == true && !startTimeOptions.isEmpty && startTime < endTime &&
        (!StaffRoleHelper.requiresApartmentSelection || selectedApartment != nil)
    }

    private func selectionChanged() {
        normalizeTimeSelection()
        isAvailable = nil
        saveError = nil
        Task { await refreshAvailability() }
    }

    private func normalizeTimeSelection() {
        guard let first = startTimeOptions.first else {
            isAvailable = false
            return
        }
        if !startTimeOptions.contains(startTime) {
            startTime = first
        }
        if !endTimeOptions.contains(endTime) {
            endTime = endTimeOptions.first ?? startTime
        }
    }

    private func refreshAvailability() async {
        bookedSlots = await bookedSlotsForArea(area, date)
        guard startTime < endTime, !startTimeOptions.isEmpty else {
            isAvailable = false
            return
        }
        isCheckingAvailability = true
        isAvailable = await checkAvailability(area, date, startTime, endTime)
        isCheckingAvailability = false
        if isAvailable == false {
            saveError = "Escolha outro horário ou outra data."
        }
    }

    private func saveReservation() {
        guard canSave, let facilityTimeZone else { return }
        isSaving = true
        saveError = nil

        let reservation = Reservation(
            area: area,
            date: date,
            startTime: startTime,
            endTime: endTime,
            status: .confirmed,
            reservationCode: "",
            fee: area.fee
        )
        reservation.facilityTimeZone = facilityTimeZone

        Task { @MainActor in
            if let addedReservation = await onSave(reservation) {
                savedReservation = addedReservation
            } else {
                isAvailable = false
                saveError = "O horário acabou de ser reservado. Escolha outro horário."
            }
            isSaving = false
        }
    }
}

#Preview {
    NavigationStack {
        ReservationsView()
    }
}
