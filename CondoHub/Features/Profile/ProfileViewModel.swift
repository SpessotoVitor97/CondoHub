import Foundation
import Combine

@MainActor
final class ProfileViewModel: ObservableObject {
    @Published private(set) var apartment: Apartment?
    @Published private(set) var isLoading = false
    @Published private(set) var error: AppError?

    private let apartmentRepository: ApartmentRepositoryProtocol

    init(apartmentRepository: ApartmentRepositoryProtocol) {
        self.apartmentRepository = apartmentRepository
    }

    func loadApartment(for user: User?) async {
        guard let user else {
            apartment = nil
            error = nil
            return
        }

        isLoading = true
        defer { isLoading = false }

        do {
            apartment = try await apartmentRepository.getApartmentByUser(userId: user.id)
            error = nil
        } catch {
            apartment = nil
            self.error = .dataError("Não foi possível carregar os dados do apartamento.")
        }
    }
}
