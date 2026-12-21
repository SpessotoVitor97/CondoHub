//
//  DeliveriesView.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import SwiftUI

struct DeliveriesView: View {
    @Environment(\.dismiss) private var dismiss
    @StateObject private var viewModel: DeliveriesViewModel
    @State private var selectedTab: DeliveryTab = .active
    private let showsCloseButton: Bool
    
    enum DeliveryTab: String, CaseIterable {
        case active = "Ativas"
        case history = "Histórico"
    }
    
    init(viewModel: DeliveriesViewModel? = nil, showsCloseButton: Bool = false) {
        self.showsCloseButton = showsCloseButton
        if let viewModel = viewModel {
            self._viewModel = StateObject(wrappedValue: viewModel)
        } else {
            let container = DependencyContainer.shared
            self._viewModel = StateObject(wrappedValue: DeliveriesViewModel(
                deliveryRepository: container.deliveryRepository,
                deliveriesUseCase: container.deliveriesUseCase
            ))
        }
    }
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                // Tab selector
                FilterTabs(
                    title: "Encomendas",
                    options: DeliveryTab.allCases,
                    selection: $selectedTab,
                    label: { $0.rawValue }
                )
                .padding(.horizontal, Spacing.page)
                .padding(.top, Spacing.sm)
                
                // Content
                Group {
                    if viewModel.isLoading {
                        LoadingView(message: "Carregando encomendas...")
                    } else if let error = viewModel.error {
                        ErrorView(
                            error: error,
                            onRetry: {
                                Task { await viewModel.loadDeliveries() }
                            }
                        )
                    } else if filteredDeliveries.isEmpty {
                        EmptyState(
                            imageName: "cube.box.fill",
                            title: "Nenhuma encomenda",
                            message: selectedTab == .active 
                                ? "Você não tem encomendas ativas." 
                                : "Não há histórico de encomendas."
                        )
                    } else {
                        List {
                            ForEach(filteredDeliveries, id: \.id) { delivery in
                                Card(padding: 0) {
                                    DeliveryRow(delivery: delivery)
                                }
                                    .contentShape(Rectangle())
                                    .listRowBackground(Color.clear)
                                    .listRowSeparator(.hidden)
                                    .listRowInsets(EdgeInsets(top: 5, leading: Spacing.page, bottom: 5, trailing: Spacing.page))
                                    .onTapGesture {
                                        viewModel.selectDelivery(delivery)
                                    }
                                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                                        if canMarkPickedUp && delivery.status == .readyForPickup {
                                            Button {
                                                Task {
                                                    await viewModel.markAsPickedUp(delivery)
                                                }
                                            } label: {
                                                Label("Retirar", systemImage: "checkmark")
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
            .navigationTitle("Encomendas")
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
                await viewModel.loadDeliveries()
            }
            .refreshable {
                await viewModel.loadDeliveries()
            }
            .sheet(item: $viewModel.selectedDelivery) { delivery in
                DeliveryDetailView(
                    delivery: delivery,
                    canMarkPickedUp: canMarkPickedUp,
                    onMarkAsPickedUp: {
                        await viewModel.markAsPickedUp(delivery)
                    }
                )
            }
        }
        .appPageBackground()
    }
    
    private var canMarkPickedUp: Bool {
        if DependencyContainer.shared.isUsingMockData {
            return true
        }
        let role = DependencyContainer.shared.authService.currentUser?.role
        return role == .staff || role == .administrator
    }

    private var filteredDeliveries: [Delivery] {
        switch selectedTab {
        case .active:
            return viewModel.deliveries.filter { $0.status != .pickedUp }
                .sorted { $0.receivedAt > $1.receivedAt }
        case .history:
            return viewModel.deliveries.filter { $0.status == .pickedUp }
                .sorted { $0.pickupAt ?? $0.receivedAt > $1.pickupAt ?? $1.receivedAt }
        }
    }
}

// MARK: - Delivery Row
struct DeliveryRow: View {
    let delivery: Delivery
    
    var body: some View {
        HStack(spacing: Spacing.md) {
            // Icon
            ZStack {
                Circle()
                    .fill(statusColor.opacity(0.15))
                    .frame(width: 50, height: 50)
                
                Image(systemName: "cube.box.fill")
                    .foregroundColor(statusColor)
                    .font(.title3)
            }
            
            // Info
            VStack(alignment: .leading, spacing: 4) {
                Text(delivery.company)
                    .font(.headline)
                    .foregroundColor(.text)
                
                Text(delivery.trackingNumber)
                    .font(.caption)
                    .foregroundColor(.secondaryText)
                
                Text(Formatter.shared.formatRelativeDate(delivery.receivedAt))
                    .font(.caption)
                    .foregroundColor(.secondaryText)
            }
            
            Spacer()
            
            // Status
            StatusBadge(text: delivery.status.displayName, color: statusBadgeColor)
        }
        .padding(.vertical, Spacing.sm)
    }
    
    private var statusColor: Color {
        switch delivery.status {
        case .expected: return Color(red: 1.0, green: 0.58, blue: 0.0)
        case .received: return Color(red: 0.0, green: 0.48, blue: 0.96)
        case .readyForPickup: return Color(red: 0.2, green: 0.78, blue: 0.35)
        case .pickedUp: return Color(red: 0.6, green: 0.6, blue: 0.6)
        }
    }
    
    private var statusBadgeColor: StatusBadge.StatusColor {
        switch delivery.status {
        case .expected: return .warning
        case .received: return .info
        case .readyForPickup: return .success
        case .pickedUp: return .neutral
        }
    }
}

// MARK: - Delivery Detail View
struct DeliveryDetailView: View {
    let delivery: Delivery
    var canMarkPickedUp: Bool = false
    var onMarkAsPickedUp: (() async -> Void)? = nil
    @Environment(\.dismiss) private var dismiss
    @State private var isMarkingPickedUp = false
    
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
                            
                            Image(systemName: "cube.box.fill")
                                .foregroundColor(statusColor)
                                .font(.largeTitle)
                        }
                        
                        Text(delivery.company)
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.text)
                        
                        StatusBadge(text: delivery.status.displayName, color: statusBadgeColor)
                    }
                    
                    Divider()
                    
                    // Details
                    VStack(spacing: Spacing.md) {
                        DetailRow(label: "Rastreamento", value: delivery.trackingNumber)
                        DetailRow(label: "Empresa", value: delivery.company)
                        DetailRow(label: "Recebido em", value: Formatter.shared.formatDateTime(delivery.receivedAt))
                        
                        if let pickupAt = delivery.pickupAt {
                            DetailRow(label: "Retirado em", value: Formatter.shared.formatDateTime(pickupAt))
                        }
                    }
                    
                    Spacer()
                    
                    // Action button (staff/concierge only) or resident status note
                    if delivery.status == .readyForPickup {
                        if canMarkPickedUp {
                            PrimaryButton(
                                title: "Marcar como retirado",
                                action: {
                                    Task {
                                        await markAsPickedUp()
                                    }
                                },
                                isLoading: isMarkingPickedUp
                            )
                            .padding(.horizontal, Spacing.md)
                        } else {
                            Text("Disponível na portaria. A equipe confirmará a retirada.")
                                .font(.footnote)
                                .foregroundColor(.secondaryText)
                                .multilineTextAlignment(.center)
                                .padding(.horizontal, Spacing.md)
                        }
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
        switch delivery.status {
        case .expected: return Color(red: 1.0, green: 0.58, blue: 0.0)
        case .received: return Color(red: 0.0, green: 0.48, blue: 0.96)
        case .readyForPickup: return Color(red: 0.2, green: 0.78, blue: 0.35)
        case .pickedUp: return Color(red: 0.6, green: 0.6, blue: 0.6)
        }
    }
    
    private var statusBadgeColor: StatusBadge.StatusColor {
        switch delivery.status {
        case .expected: return .warning
        case .received: return .info
        case .readyForPickup: return .success
        case .pickedUp: return .neutral
        }
    }
    
    private func markAsPickedUp() async {
        isMarkingPickedUp = true
        await onMarkAsPickedUp?()
        isMarkingPickedUp = false
        dismiss()
    }
}

#Preview {
    NavigationStack {
        DeliveriesView()
    }
}
