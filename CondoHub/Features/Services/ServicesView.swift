import SwiftUI

struct ServicesView: View {
    @State private var selectedService: ServiceRoute?

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: Spacing.section) {
                    VStack(alignment: .leading, spacing: Spacing.sm) {
                        Text("O essencial da vida em comunidade.")
                            .font(.title1)
                            .foregroundColor(.text)
                            .fixedSize(horizontal: false, vertical: true)

                        Text("Acesse seus serviços sem sair de casa.")
                            .font(.body)
                            .foregroundColor(.secondaryText)
                    }

                    Button {
                        selectedService = .concierge
                    } label: {
                        HStack(spacing: Spacing.md) {
                            IconBadge(icon: "message.fill", color: .brandGreen, size: 48, filled: true)

                            VStack(alignment: .leading, spacing: 4) {
                                Text("Precisa de ajuda?")
                                    .font(.headline)
                                    .foregroundColor(.white)
                                Text("Fale com a portaria")
                                    .font(.subheadline)
                                    .foregroundColor(.white.opacity(0.72))
                            }

                            Spacer()

                            Image(systemName: "arrow.up.right")
                                .font(.headline)
                                .foregroundColor(.white.opacity(0.8))
                        }
                        .padding(Spacing.md)
                        .background(Color.primaryGradient, in: RoundedRectangle(cornerRadius: CornerRadius.lg, style: .continuous))
                    }
                    .buttonStyle(.plain)

                    VStack(alignment: .leading, spacing: Spacing.md) {
                        SectionHeader(title: "Para o dia a dia", subtitle: "Acesso rápido aos seus serviços")

                        LazyVGrid(
                            columns: [GridItem(.flexible(), spacing: Spacing.sm), GridItem(.flexible(), spacing: Spacing.sm)],
                            spacing: Spacing.sm
                        ) {
                            serviceTile(.visitors, title: "Visitantes", subtitle: "Acessos e convites", icon: "person.badge.plus", color: .brandPrimary)
                            serviceTile(.deliveries, title: "Encomendas", subtitle: "Acompanhe entregas", icon: "shippingbox.fill", color: .brandGreen)
                            serviceTile(.maintenance, title: "Manutenção", subtitle: "Reparos e pedidos", icon: "wrench.and.screwdriver.fill", color: .brandOrange)
                            serviceTile(.payments, title: "Pagamentos", subtitle: "Taxas e faturas", icon: "creditcard.fill", color: .brandRed)
                            serviceTile(.reservations, title: "Reservas", subtitle: "Áreas comuns", icon: "calendar", color: .brandPrimary)
                            serviceTile(.documents, title: "Documentos", subtitle: "Regras e atas", icon: "doc.text.fill", color: .brandGreen)
                        }
                    }

                    HStack(spacing: Spacing.sm) {
                        serviceTile(.emergency, title: "Emergência", subtitle: "Telefones úteis", icon: "cross.case.fill", color: .brandRed)
                        serviceTile(.concierge, title: "Portaria", subtitle: "Atendimento 24h", icon: "bell.badge.fill", color: .brandOrange)
                    }
                }
                .padding(.horizontal, Spacing.page)
                .padding(.top, Spacing.md)
                .padding(.bottom, Spacing.xxl)
            }
            .scrollIndicators(.hidden)
            .navigationTitle("Serviços")
            .navigationBarTitleDisplayMode(.large)
            .sheet(item: $selectedService) { service in
                switch service {
                case .visitors:
                    VisitorsView(showsCloseButton: true)
                case .deliveries:
                    DeliveriesView(showsCloseButton: true)
                case .maintenance:
                    MaintenanceView(showsCloseButton: true)
                case .payments:
                    PaymentsView(showsCloseButton: true)
                case .reservations:
                    ReservationsView(showsCloseButton: true)
                case .documents:
                    DocumentsView()
                case .concierge:
                    ConciergeView()
                case .emergency:
                    NavigationStack { EmergencyView() }
                }
            }
        }
        .appPageBackground()
    }

    private func serviceTile(
        _ route: ServiceRoute,
        title: String,
        subtitle: String,
        icon: String,
        color: Color
    ) -> some View {
        Button {
            selectedService = route
        } label: {
            VStack(alignment: .leading, spacing: Spacing.sm) {
                HStack {
                    IconBadge(icon: icon, color: color, size: 42)
                    Spacer(minLength: 0)
                    Image(systemName: "arrow.up.right")
                        .font(.caption.weight(.bold))
                        .foregroundColor(.tertiaryText)
                }

                VStack(alignment: .leading, spacing: 3) {
                    Text(title)
                        .font(.headline)
                        .foregroundColor(.text)
                    Text(subtitle)
                        .font(.caption)
                        .foregroundColor(.secondaryText)
                        .lineLimit(1)
                }
            }
            .frame(maxWidth: .infinity, minHeight: 112, alignment: .leading)
            .padding(Spacing.md)
            .background(Color.cardBackground, in: RoundedRectangle(cornerRadius: CornerRadius.md, style: .continuous))
            .overlay {
                RoundedRectangle(cornerRadius: CornerRadius.md, style: .continuous)
                    .stroke(Color.border, lineWidth: 1)
            }
        }
        .buttonStyle(.plain)
        .accessibilityLabel("\(title), \(subtitle)")
    }
}

private enum ServiceRoute: String, Identifiable {
    case visitors
    case deliveries
    case maintenance
    case payments
    case reservations
    case documents
    case concierge
    case emergency

    var id: String { rawValue }
}

#Preview {
    ServicesView()
}
