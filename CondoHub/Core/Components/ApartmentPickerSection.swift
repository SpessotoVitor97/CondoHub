//
//  ApartmentPickerSection.swift
//  CondoHub
//

import Foundation
import SwiftUI

final class StaffApartmentContext: @unchecked Sendable {
    private let lock = NSLock()
    private var _selectedApartmentId: UUID?

    var selectedApartmentId: UUID? {
        get {
            lock.lock()
            defer { lock.unlock() }
            return _selectedApartmentId
        }
        set {
            lock.lock()
            defer { lock.unlock() }
            _selectedApartmentId = newValue
        }
    }

    func clear() {
        selectedApartmentId = nil
    }
}

enum StaffRoleHelper {
    static var requiresApartmentSelection: Bool {
        guard !DependencyContainer.shared.isUsingMockData else { return false }
        let role = DependencyContainer.shared.authService.currentUser?.role
        return role == .staff || role == .administrator
    }
}

struct ApartmentPickerSection: View {
    @Binding var selectedApartment: Apartment?
    @State private var showingPicker = false

    var body: some View {
        Section {
            Button {
                showingPicker = true
            } label: {
                HStack {
                    Text("Apartamento")
                        .foregroundColor(.text)
                    Spacer()
                    Text(selectedLabel)
                        .foregroundColor(selectedApartment == nil ? .secondaryText : .brandBlue)
                    Image(systemName: "chevron.right")
                        .font(.caption)
                        .foregroundColor(.secondaryText)
                }
            }
            .accessibilityIdentifier("staff.apartmentPicker")
        } header: {
            Text("Unidade")
        } footer: {
            if selectedApartment == nil {
                Text("Selecione o apartamento vinculado a este registro.")
            }
        }
        .sheet(isPresented: $showingPicker) {
            ApartmentSearchSheet(selectedApartment: $selectedApartment)
        }
        .onChange(of: selectedApartment?.id) { _, newId in
            DependencyContainer.shared.staffApartmentContext.selectedApartmentId = newId
        }
    }

    private var selectedLabel: String {
        guard let apartment = selectedApartment else {
            return "Selecionar"
        }
        return "\(apartment.building) · Apto \(apartment.number)"
    }
}

enum StaffApartmentSearch {
    static func query(
        for input: String,
        sleep: (Duration) async throws -> Void = { try await Task.sleep(for: $0) }
    ) async throws -> String {
        let query = input.trimmingCharacters(in: .whitespacesAndNewlines)
        if !query.isEmpty {
            try await sleep(.milliseconds(250))
        }
        try Task.checkCancellation()
        return query
    }
}

struct ApartmentSearchSheet: View {
    private struct Search: Equatable {
        let text: String
        let retry: Int
    }

    @Environment(\.dismiss) private var dismiss
    @Binding var selectedApartment: Apartment?
    @State private var apartments: [Apartment] = []
    @State private var searchText = ""
    @State private var isLoading = true
    @State private var loadError: String?
    @State private var retry = 0

    var body: some View {
        let search = Search(text: searchText, retry: retry)
        NavigationStack {
            Group {
                if isLoading {
                    LoadingView(message: "Carregando apartamentos...")
                } else if let loadError {
                    VStack(spacing: Spacing.md) {
                        Text(loadError)
                            .font(.subheadline)
                            .foregroundColor(.brandRed)
                            .multilineTextAlignment(.center)
                        Button("Tentar novamente") {
                            retry += 1
                        }
                    }
                    .padding()
                } else if apartments.isEmpty {
                    EmptyState(
                        imageName: "building.2",
                        title: "Nenhum apartamento",
                        message: searchText.isEmpty
                            ? "Nenhum apartamento disponível."
                            : "Nenhum apartamento encontrado para \"\(searchText)\"."
                    )
                } else {
                    List(apartments, id: \.id) { apartment in
                        Button {
                            selectedApartment = apartment
                            DependencyContainer.shared.staffApartmentContext.selectedApartmentId = apartment.id
                            dismiss()
                        } label: {
                            HStack {
                                VStack(alignment: .leading, spacing: 2) {
                                    Text("Apto \(apartment.number)")
                                        .font(.headline)
                                        .foregroundColor(.text)
                                    Text("\(apartment.building) · \(apartment.floor)º andar")
                                        .font(.caption)
                                        .foregroundColor(.secondaryText)
                                }
                                Spacer()
                                if selectedApartment?.id == apartment.id {
                                    Image(systemName: "checkmark")
                                        .foregroundColor(.brandBlue)
                                }
                            }
                        }
                    }
                }
            }
            .navigationTitle("Selecionar apartamento")
            .navigationBarTitleDisplayMode(.inline)
            .searchable(text: $searchText, prompt: "Buscar por número, bloco ou morador")
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("Cancelar") { dismiss() }
                }
            }
            .task(id: search) {
                await loadApartments(query: search.text)
            }
        }
    }

    private func loadApartments(query: String) async {
        guard !Task.isCancelled else { return }
        isLoading = true
        loadError = nil
        do {
            let trimmed = try await StaffApartmentSearch.query(for: query)
            let results = try await DependencyContainer.shared.apartmentRepository.searchApartments(query: trimmed)
            try Task.checkCancellation()
            apartments = results
        } catch {
            guard !Task.isCancelled else { return }
            loadError = "Não foi possível carregar a lista de apartamentos."
        }
        isLoading = false
    }
}
