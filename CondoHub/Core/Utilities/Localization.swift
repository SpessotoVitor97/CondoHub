//
//  Localization.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation

enum Localization {
    static let portuguese = "pt-BR"
    static let english = "en"
    
    static var currentLanguage: String {
        return Locale.current.language.languageCode?.identifier ?? "pt"
    }
}

// String extensions for localization
extension String {
    func localized() -> String {
        return NSLocalizedString(self, comment: "")
    }
}

// Localized strings - would normally be in Localizable.strings
struct L10n {
    // Common
    static let ok = "OK"
    static let cancel = "Cancelar"
    static let save = "Salvar"
    static let delete = "Excluir"
    static let edit = "Editar"
    static let done = "Concluído"
    static let loading = "Carregando..."
    static let error = "Erro"
    static let success = "Sucesso"
    static let retry = "Tentar novamente"
    
    // Authentication
    static let welcome = "Bem-vindo"
    static let signIn = "Entrar"
    static let signUp = "Criar conta"
    static let signOut = "Sair"
    static let email = "E-mail"
    static let password = "Senha"
    static let confirmPassword = "Confirmar senha"
    static let forgotPassword = "Esqueci minha senha"
    static let noAccount = "Não tem uma conta?"
    static let hasAccount = "Já tem uma conta?"
    static let createAccount = "Criar conta"
    static let name = "Nome"
    static let phone = "Telefone"
    
    // Home
    static let home = "Início"
    static let goodMorning = "Bom dia"
    static let goodAfternoon = "Boa tarde"
    static let goodEvening = "Boa noite"
    static let apartment = "Apartamento"
    static let quickActions = "Ações rápidas"
    static let upcoming = "Próximos"
    static let announcements = "Anúncios"
    static let registerVisitor = "Registrar visitante"
    static let reserveArea = "Reservar área"
    static let maintenance = "Manutenção"
    static let delivery = "Encomendas"
    static let payments = "Pagamentos"
    static let concierge = "Portaria"
    
    // Services
    static let services = "Serviços"
    static let visitors = "Visitantes"
    static let deliveries = "Encomendas"
    static let maintenanceRequests = "Solicitações de manutenção"
    static let documents = "Documentos"
    static let lostAndFound = "Achados e perdidos"
    static let complaints = "Reclamações e sugestões"
    static let emergencyContacts = "Contatos de emergência"
    static let rules = "Regras e regulamentos"
    
    // Visitors
    static let visitorName = "Nome do visitante"
    static let visitorPhone = "Telefone do visitante"
    static let visitDate = "Data da visita"
    static let arrivalTime = "Horário de chegada"
    static let departureTime = "Horário de saída"
    static let visitorType = "Tipo de visitante"
    static let vehicle = "Veículo"
    static let notes = "Observações"
    static let accessCode = "Código de acesso"
    static let upcomingVisitors = "Próximos visitantes"
    static let visitorHistory = "Histórico de visitantes"
    static let cancelVisitor = "Cancelar visitante"
    static let shareAccess = "Compartilhar acesso"
    
    // Deliveries
    static let company = "Empresa"
    static let trackingNumber = "Número de rastreio"
    static let receivedAt = "Recebido em"
    static let pickupAt = "Retirado em"
    static let markAsPickedUp = "Marcar como retirado"
    static let readyForPickup = "Pronto para retirada"
    static let pickedUp = "Retirado"
    
    // Maintenance
    static let category = "Categoria"
    static let title = "Título"
    static let description = "Descrição"
    static let priority = "Prioridade"
    static let preferredDate = "Data preferencial"
    static let photos = "Fotos"
    static let staffComment = "Comentário da equipe"
    static let createRequest = "Criar solicitação"
    static let activeRequests = "Solicitações ativas"
    static let requestHistory = "Histórico de solicitações"
    
    // Payments
    static let outstandingBalance = "Saldo devedor"
    static let dueDate = "Data de vencimento"
    static let paymentMethod = "Método de pagamento"
    static let payNow = "Pagar agora"
    static let paymentHistory = "Histórico de pagamentos"
    static let invoiceDetails = "Detalhes da fatura"
    static let referenceMonth = "Mês de referência"
    static let paid = "Pago"
    static let pending = "Pendente"
    static let overdue = "Atrasado"
    
    // Reservations
    static let reservations = "Reservas"
    static let area = "Área"
    static let date = "Data"
    static let time = "Horário"
    static let fee = "Taxa"
    static let reservationCode = "Código da reserva"
    static let cancelReservation = "Cancelar reserva"
    static let upcomingReservations = "Próximas reservas"
    static let availableAreas = "Áreas disponíveis"
    static let capacity = "Capacidade"
    static let openingHours = "Horário de funcionamento"
    
    // Community
    static let community = "Comunidade"
    static let communityBoard = "Mural da comunidade"
    static let createPost = "Criar post"
    static let reportPost = "Denunciar post"
    static let forSale = "Venda"
    static let lostAndFoundCategory = "Achados e perdidos"
    static let recommendations = "Recomendações"
    static let general = "Geral"
    
    // Profile
    static let profile = "Perfil"
    static let myApartment = "Meu apartamento"
    static let household = "Moradores"
    static let vehicles = "Veículos"
    static let settings = "Configurações"
    static let notifications = "Notificações"
    static let language = "Idioma"
    static let appearance = "Aparência"
    static let privacy = "Privacidade"
    static let security = "Segurança"
    static let faceID = "Face ID"
    static let support = "Suporte"
    static let helpCenter = "Central de ajuda"
    static let contactConcierge = "Contatar portaria"
    static let reportProblem = "Reportar problema"
    static let terms = "Termos de uso"
    static let privacyPolicy = "Política de privacidade"
    
    // Emergency
    static let emergency = "Emergência"
    static let callConcierge = "Chamar portaria"
    static let callSecurity = "Chamar segurança"
    static let callFireDepartment = "Bombeiros"
    static let callPolice = "Polícia"
    static let callAmbulance = "Ambulância"
    
    // Messages
    static let noItems = "Nenhum item encontrado"
    static let noVisitors = "Você ainda não possui visitantes."
    static let noDeliveries = "Você ainda não possui encomendas."
    static let noMaintenance = "Você ainda não possui solicitações de manutenção."
    static let noReservations = "Você ainda não possui reservas."
    static let noPosts = "Nenhum post no mural."
    static let noDocuments = "Nenhum documento encontrado."
    
    // Errors
    static let genericError = "Ocorreu um erro. Tente novamente."
    static let networkError = "Erro de conexão. Verifique sua internet."
    static let authenticationError = "Erro de autenticação."
    static let invalidCredentials = "Credenciais inválidas."
    static let emailAlreadyExists = "Este e-mail já está cadastrado."
}
