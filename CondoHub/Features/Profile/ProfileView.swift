import SwiftUI

struct ProfileView: View {
    @EnvironmentObject var authService: AuthService
    @StateObject private var viewModel: ProfileViewModel
    @State private var showingResetConfirmation = false

    init(viewModel: ProfileViewModel? = nil) {
        if let viewModel {
            self._viewModel = StateObject(wrappedValue: viewModel)
        } else {
            let container = DependencyContainer.shared
            self._viewModel = StateObject(
                wrappedValue: ProfileViewModel(apartmentRepository: container.apartmentRepository)
            )
        }
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.section) {
                    profileHeader

                    Card {
                        VStack(alignment: .leading, spacing: Spacing.md) {
                            SectionHeader(title: "Meu apartamento", eyebrow: "RESIDÊNCIA")

                            if let apartment = viewModel.apartment {
                                profileDetail("building.2.fill", "\(apartment.building) · Apartamento \(apartment.number)")
                                profileDetail("stairs", "Andar \(apartment.floor)")

                                if !apartment.parkingSpaces.isEmpty {
                                    profileDetail("car.fill", "Vagas \(apartment.parkingSpaces.joined(separator: ", "))")
                                }
                                if let storageUnit = apartment.storageUnit {
                                    profileDetail("shippingbox.fill", "Depósito \(storageUnit)")
                                }

                                if let members = apartment.householdMembers, !members.isEmpty {
                                    Divider().overlay(Color.border)
                                    Text("MORADORES")
                                        .font(.caption2.weight(.bold))
                                        .tracking(1)
                                        .foregroundColor(.secondaryText)
                                    ForEach(members, id: \.id) { member in
                                        profileDetail("person.fill", "\(member.name) · \(member.relationship)")
                                    }
                                }

                                if let vehicles = apartment.vehicles, !vehicles.isEmpty {
                                    Divider().overlay(Color.border)
                                    Text("VEÍCULOS")
                                        .font(.caption2.weight(.bold))
                                        .tracking(1)
                                        .foregroundColor(.secondaryText)
                                    ForEach(vehicles, id: \.id) { vehicle in
                                        profileDetail("car.fill", "\(vehicle.model) · \(vehicle.licensePlate)")
                                    }
                                }

                                if let pets = apartment.pets, !pets.isEmpty {
                                    Divider().overlay(Color.border)
                                    Text("PETS")
                                        .font(.caption2.weight(.bold))
                                        .tracking(1)
                                        .foregroundColor(.secondaryText)
                                    ForEach(pets, id: \.id) { pet in
                                        profileDetail("pawprint.fill", "\(pet.name) · \(pet.species)")
                                    }
                                }
                            } else if viewModel.isLoading {
                                ProgressView("Carregando apartamento…")
                                    .tint(.brandPrimary)
                                    .font(.subheadline)
                                    .frame(maxWidth: .infinity, alignment: .leading)
                            } else if let error = viewModel.error {
                                ErrorView(error: error, onRetry: {
                                    Task { await viewModel.loadApartment(for: authService.currentUser) }
                                })
                            }
                        }
                    }

                    if DependencyContainer.shared.isUsingMockData {
                        VStack(alignment: .leading, spacing: Spacing.md) {
                            SectionHeader(title: "Sessão de demonstração", subtitle: "Os dados ficam apenas neste dispositivo.")

                            Button {
                                showingResetConfirmation = true
                            } label: {
                                HStack(spacing: Spacing.md) {
                                    IconBadge(icon: "arrow.counterclockwise", color: .brandPrimary, size: 44)
                                    VStack(alignment: .leading, spacing: 3) {
                                        Text("Reiniciar demonstração")
                                            .font(.headline)
                                            .foregroundColor(.text)
                                        Text("Voltar aos dados de exemplo")
                                            .font(.caption)
                                            .foregroundColor(.secondaryText)
                                    }
                                    Spacer()
                                    Image(systemName: "chevron.right")
                                        .font(.caption.weight(.bold))
                                        .foregroundColor(.tertiaryText)
                                }
                                .padding(Spacing.md)
                                .background(Color.cardBackground, in: RoundedRectangle(cornerRadius: CornerRadius.md, style: .continuous))
                                .overlay {
                                    RoundedRectangle(cornerRadius: CornerRadius.md, style: .continuous)
                                        .stroke(Color.border, lineWidth: 1)
                                }
                            }
                            .buttonStyle(.plain)
                        }
                    }

                    Button(role: .destructive, action: handleSignOut) {
                        Label("Sair da conta", systemImage: "arrow.right.square.fill")
                            .font(.headline)
                            .frame(maxWidth: .infinity, minHeight: 54)
                            .foregroundColor(.brandRed)
                            .background(Color.brandRed.opacity(0.09), in: RoundedRectangle(cornerRadius: CornerRadius.md, style: .continuous))
                    }
                    .buttonStyle(.plain)
                    .accessibilityIdentifier("profile.signOut")
                }
                .padding(.horizontal, Spacing.page)
                .padding(.top, Spacing.md)
                .padding(.bottom, Spacing.xxl)
            }
            .scrollIndicators(.hidden)
            .navigationTitle("Perfil")
            .navigationBarTitleDisplayMode(.large)
            .task(id: authService.currentUser?.id) {
                await viewModel.loadApartment(for: authService.currentUser)
            }
            .alert("Reiniciar demonstração?", isPresented: $showingResetConfirmation) {
                Button("Cancelar", role: .cancel) {}
                Button("Reiniciar", role: .destructive, action: resetDemo)
            } message: {
                Text("Os dados de exemplo serão restaurados ao estado inicial.")
            }
        }
        .appPageBackground()
    }

    private var profileHeader: some View {
        HStack(spacing: Spacing.md) {
            ZStack {
                Circle()
                    .fill(Color.primaryGradient)
                    .frame(width: 74, height: 74)

                Text(initials)
                    .font(.title2.weight(.bold))
                    .foregroundColor(.white)
            }
            .accessibilityHidden(true)

            VStack(alignment: .leading, spacing: 4) {
                Text(authService.currentUser?.name ?? "Morador")
                    .font(.title3)
                    .foregroundColor(.text)
                Text(authService.currentUser?.email ?? "")
                    .font(.subheadline)
                    .foregroundColor(.secondaryText)
            }

            Spacer(minLength: 0)
        }
        .padding(.vertical, Spacing.sm)
    }

    private var initials: String {
        let parts = (authService.currentUser?.name ?? "Morador")
            .split(whereSeparator: \.isWhitespace)
        return parts.prefix(2).map { String($0.prefix(1)) }.joined()
    }

    private func profileDetail(_ icon: String, _ value: String) -> some View {
        HStack(spacing: Spacing.sm) {
            Image(systemName: icon)
                .font(.subheadline.weight(.semibold))
                .foregroundColor(.brandPrimary)
                .frame(width: 22)
            Text(value)
                .font(.subheadline)
                .foregroundColor(.text)
            Spacer(minLength: 0)
        }
    }

    private func resetDemo() {
        let container = DependencyContainer.shared
        container.resetDemoSession()
        Task {
            await viewModel.loadApartment(for: authService.currentUser)
            await container.homeCoordinatorViewModel.loadAllData()
        }
    }

    private func handleSignOut() {
        Task {
            try? await authService.signOut()
        }
    }
}

#Preview {
    ProfileView()
        .environmentObject(MockAuthService(isAuthenticated: true) as AuthService)
}
