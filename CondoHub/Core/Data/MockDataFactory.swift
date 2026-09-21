//
//  MockDataFactory.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation

/// Factory class responsible for generating mock data for testing and development
/// Follows Single Responsibility Principle: only handles data generation
class MockDataFactory {
    
    // MARK: - User Data
    static func createMockUser() -> User {
        return User(
            name: "Vitor",
            email: "resident@condohub.app",
            phone: "+55 11 98765-4321",
            role: .resident,
            avatar: nil,
            apartmentId: UUID(uuidString: "12345678-1234-1234-1234-123456789012"),
            isFaceIDEnabled: false,
            pin: nil
        )
    }
    
    // MARK: - Apartment Data
    static func createMockApartment() -> Apartment {
        return Apartment(
            number: "1204",
            building: "Torre A",
            floor: 12,
            parkingSpaces: ["V-102", "V-103"],
            storageUnit: "S-204"
        )
    }
    
    // MARK: - Delivery Data
    static func createMockDeliveries() -> [Delivery] {
        let today = Date()
        let thisMorning = Calendar.current.date(byAdding: .hour, value: -2, to: today)!
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: today)!
        
        return [
            Delivery(
                company: "Amazon",
                trackingNumber: "AMZ123456789",
                receivedAt: thisMorning,
                status: .readyForPickup
            ),
            Delivery(
                company: "Shopee",
                trackingNumber: "SHP987654321",
                receivedAt: yesterday,
                status: .pickedUp,
                pickupAt: thisMorning
            )
        ]
    }
    
    // MARK: - Visitor Data
    static func createMockVisitors() -> [Visitor] {
        let today = Date()
        let tomorrow = Calendar.current.date(byAdding: .day, value: 1, to: today)!
        let nextWeek = Calendar.current.date(byAdding: .day, value: 7, to: today)!
        
        return [
            Visitor(
                name: "Maria Silva",
                phone: "+55 11 91234-5678",
                arrivalDate: tomorrow,
                expirationDate: Calendar.current.date(byAdding: .hour, value: 4, to: tomorrow)!,
                vehicle: "ABC-1234",
                accessCode: "VIS789",
                status: .pending,
                visitorType: .guest
            ),
            Visitor(
                name: "João Santos",
                phone: "+55 11 98765-4321",
                arrivalDate: nextWeek,
                expirationDate: Calendar.current.date(byAdding: .hour, value: 2, to: nextWeek)!,
                vehicle: nil,
                accessCode: "VIS123",
                status: .pending,
                visitorType: .service
            )
        ]
    }
    
    // MARK: - Maintenance Data
    static func createMockMaintenanceRequests() -> [MaintenanceRequest] {
        let today = Date()
        let lastWeek = Calendar.current.date(byAdding: .day, value: -7, to: today)!
        let twoDaysAgo = Calendar.current.date(byAdding: .day, value: -2, to: today)!
        
        return [
            MaintenanceRequest(
                category: .plumbing,
                title: "Vazamento na pia do banheiro",
                requestDescription: "A pia do banheiro principal está vazando. Preciso de um encanador para verificar.",
                priority: .high,
                createdAt: lastWeek,
                scheduledAt: Calendar.current.date(byAdding: .day, value: 1, to: today)!,
                status: .scheduled,
                photos: [],
                staffComment: "Técnico agendado para amanhã às 14h"
            ),
            MaintenanceRequest(
                category: .electrical,
                title: "Luz do corredor piscando",
                requestDescription: "A luz do corredor está piscando constantemente. Pode ser um problema na fiação.",
                priority: .medium,
                createdAt: twoDaysAgo,
                status: .reported,
                photos: [],
                staffComment: nil
            )
        ]
    }
    
    // MARK: - Payment Data
    static func createMockPayments() -> [Payment] {
        let today = Date()
        let nextMonth = Calendar.current.date(byAdding: .month, value: 1, to: today)!
        let lastMonth = Calendar.current.date(byAdding: .month, value: -1, to: today)!
        let twoMonthsAgo = Calendar.current.date(byAdding: .month, value: -2, to: today)!
        let threeMonthsAgo = Calendar.current.date(byAdding: .month, value: -3, to: today)!
        
        return [
            Payment(
                referenceMonth: "Setembro 2026",
                amount: 1248.50,
                dueDate: nextMonth,
                status: .pending
            ),
            Payment(
                referenceMonth: "Agosto 2026",
                amount: 1248.50,
                dueDate: lastMonth,
                paidDate: lastMonth,
                status: .paid,
                paymentMethod: .pix
            ),
            Payment(
                referenceMonth: "Julho 2026",
                amount: 1248.50,
                dueDate: twoMonthsAgo,
                paidDate: twoMonthsAgo,
                status: .paid,
                paymentMethod: .creditCard
            ),
            Payment(
                referenceMonth: "Junho 2026",
                amount: 1248.50,
                dueDate: threeMonthsAgo,
                paidDate: threeMonthsAgo,
                status: .paid,
                paymentMethod: .bankSlip
            )
        ]
    }
    
    // MARK: - Announcement Data
    static func createMockAnnouncements() -> [Announcement] {
        let today = Date()
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: today)!
        let twoDaysAgo = Calendar.current.date(byAdding: .day, value: -2, to: today)!
        let lastWeek = Calendar.current.date(byAdding: .day, value: -7, to: today)!
        
        return [
            Announcement(
                title: "Manutenção de água programada",
                body: "Teremos manutenção no sistema hidráulico do prédio na próxima terça-feira, das 09:00 às 12:00. Durante este período, haverá intermitência no fornecimento de água.",
                category: .maintenance,
                createdAt: today,
                isRead: false,
                attachments: []
            ),
            Announcement(
                title: "Reunião de condôminos",
                body: "Convidamos todos os moradores para a reunião mensal de condôminos, que acontecerá no salão de festas no dia 25 deste mês às 19:30.",
                category: .community,
                createdAt: yesterday,
                isRead: false,
                attachments: []
            ),
            Announcement(
                title: "Aviso importante sobre estacionamento",
                body: "Por favor, respeitem as vagas demarcadas. Veículos estacionados em local indevido serão removidos sem aviso prévio.",
                category: .important,
                createdAt: twoDaysAgo,
                isRead: true,
                attachments: []
            ),
            Announcement(
                title: "Nova academia estará disponível",
                body: "A academia do condomínio passou por reforma e estará disponível a partir de segunda-feira. Novos equipamentos foram instalados.",
                category: .general,
                createdAt: lastWeek,
                isRead: true,
                attachments: []
            ),
            Announcement(
                title: "Limpeza das áreas comuns",
                body: "A limpeza das áreas comuns será realizada nas quintas-feiras, das 08:00 às 12:00. Pedimos a colaboração de todos.",
                category: .general,
                createdAt: lastWeek,
                isRead: true,
                attachments: []
            )
        ]
    }
    
    // MARK: - Reservation Data
    static func createMockReservations() -> [Reservation] {
        let today = Date()
        let nextSaturday = Calendar.current.date(from: Calendar.current.dateComponents([.year, .month, .day], from: today))!
        let nextSaturdayDate = Calendar.current.date(byAdding: .day, value: 6 - (Calendar.current.component(.weekday, from: today) - 1), to: nextSaturday)!
        
        return [
            Reservation(
                area: .partyRoom,
                date: nextSaturdayDate,
                startTime: "19:00",
                endTime: "23:00",
                status: .confirmed,
                reservationCode: "RES20260914001",
                fee: 150.0
            )
        ]
    }
    
    // MARK: - Notification Data
    static func createMockNotifications() -> [AppNotification] {
        let today = Date()
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: today)!
        let twoDaysAgo = Calendar.current.date(byAdding: .day, value: -2, to: today)!
        
        return [
            AppNotification(
                title: "Sua encomenda está pronta para retirada",
                body: "O pacote da Amazon chegou e está disponível na portaria.",
                date: today,
                type: .delivery,
                isRead: false
            ),
            AppNotification(
                title: "Sua solicitação de manutenção foi agendada",
                body: "O vazamento na pia será atendido amanhã às 14:00.",
                date: yesterday,
                type: .maintenance,
                isRead: false
            ),
            AppNotification(
                title: "Sua reserva começa amanhã",
                body: "Lembre-se da sua reserva do salão de festas para sábado.",
                date: yesterday,
                type: .reservation,
                isRead: false
            ),
            AppNotification(
                title: "Novo anúncio do condomínio",
                body: "Manutenção de água programada para terça-feira.",
                date: today,
                type: .announcement,
                isRead: false
            ),
            AppNotification(
                title: "Visitante autorizado com sucesso",
                body: "Maria Silva foi autorizada a visitar seu apartamento.",
                date: twoDaysAgo,
                type: .visitor,
                isRead: true
            )
        ]
    }
    
    // MARK: - Household Members Data
    static func createMockHouseholdMembers() -> [HouseholdMember] {
        return [
            HouseholdMember(
                name: "Ana Silva",
                relationship: "Esposa",
                apartmentId: UUID()
            ),
            HouseholdMember(
                name: "Pedro Silva",
                relationship: "Filho",
                apartmentId: UUID()
            )
        ]
    }
    
    // MARK: - Pets Data
    static func createMockPets() -> [Pet] {
        return [
            Pet(
                name: "Rex",
                species: "Cachorro",
                apartmentId: UUID()
            ),
            Pet(
                name: "Mimi",
                species: "Gato",
                apartmentId: UUID()
            )
        ]
    }
    
    // MARK: - Vehicles Data
    static func createMockVehicles() -> [Vehicle] {
        return [
            Vehicle(
                licensePlate: "ABC-1234",
                model: "Toyota Corolla",
                color: "Prata",
                parkingSpace: "A-101",
                apartmentId: UUID()
            ),
            Vehicle(
                licensePlate: "XYZ-5678",
                model: "Honda Civic",
                color: "Preto",
                parkingSpace: "A-102",
                apartmentId: UUID()
            )
        ]
    }
    
    // MARK: - Document Data
    static func createMockDocuments() -> [Document] {
        let today = Date()
        let lastMonth = Calendar.current.date(byAdding: .month, value: -1, to: today)!
        let twoMonthsAgo = Calendar.current.date(byAdding: .month, value: -2, to: today)!
        let threeMonthsAgo = Calendar.current.date(byAdding: .month, value: -3, to: today)!
        
        return [
            Document(
                title: "Regimento Interno do Condomínio",
                category: .rules,
                date: threeMonthsAgo,
                fileType: "PDF",
                fileSize: 2048576
            ),
            Document(
                title: "Ata da Reunião de Condôminos - Agosto 2026",
                category: .meetingMinutes,
                date: lastMonth,
                fileType: "PDF",
                fileSize: 1048576
            ),
            Document(
                title: "Balanço Mensal - Agosto 2026",
                category: .financialReports,
                date: lastMonth,
                fileType: "PDF",
                fileSize: 524288
            ),
            Document(
                title: "Regulamento de Uso das Áreas Comuns",
                category: .regulations,
                date: twoMonthsAgo,
                fileType: "PDF",
                fileSize: 1572864
            ),
            Document(
                title: "Aviso - Manutenção Elevador Torre A",
                category: .notices,
                date: today,
                fileType: "PDF",
                fileSize: 262144
            ),
            Document(
                title: "Contrato de Prestação de Serviços - Portaria 24h",
                category: .contracts,
                date: threeMonthsAgo,
                fileType: "PDF",
                fileSize: 3145728
            ),
            Document(
                title: "Formulário de Reserva de Áreas Comuns",
                category: .forms,
                date: threeMonthsAgo,
                fileType: "PDF",
                fileSize: 131072
            )
        ]
    }
    
    // MARK: - Community Post Data
    static func createMockCommunityPosts() -> [CommunityPost] {
        let today = Date()
        let yesterday = Calendar.current.date(byAdding: .day, value: -1, to: today)!
        let twoDaysAgo = Calendar.current.date(byAdding: .day, value: -2, to: today)!
        
        return [
            CommunityPost(
                title: "Sofá em ótimo estado à venda",
                body: "Vendo sofá de 3 lugares, cor cinza, em excelente estado. Medidas: 2,20m x 0,90m. Aceito propostas.",
                category: .forSale,
                authorName: "Ana Paula",
                authorApartment: "805",
                createdAt: today,
                isReported: false
            ),
            CommunityPost(
                title: "Perdi chaves do carro na garagem",
                body: "Perdi as chaves do meu carro Honda Civic na garagem do subsolo. Se alguém encontrou, por favor entre em contato.",
                category: .lostAndFound,
                authorName: "Carlos Mendes",
                authorApartment: "1502",
                createdAt: yesterday,
                isReported: false
            ),
            CommunityPost(
                title: "Recomendo o encanador João",
                body: "Precisei de um encanador urgente e o João foi excelente. Atendeu rápido e fez um trabalho de qualidade. Deixo o contato: (11) 99999-8888",
                category: .recommendations,
                authorName: "Fernanda Lima",
                authorApartment: "603",
                createdAt: twoDaysAgo,
                isReported: false
            ),
            CommunityPost(
                title: "Bem-vindos aos novos moradores!",
                body: "Gostaria de dar as boas-vindas aos novos moradores do 12º andar. Espero que se sintam em casa!",
                category: .general,
                authorName: "Roberto Costa",
                authorApartment: "1201",
                createdAt: twoDaysAgo,
                isReported: false
            )
        ]
    }
}