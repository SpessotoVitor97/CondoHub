//
//  AppError.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import Foundation

/// Custom error types for the application
enum AppError: LocalizedError {
    case networkError(String)
    case dataError(String)
    case validationError(String)
    case authenticationError(String)
    case unknownError(String)
    
    var errorDescription: String? {
        switch self {
        case .networkError(let message):
            return "Erro de rede: \(message)"
        case .dataError(let message):
            return "Erro de dados: \(message)"
        case .validationError(let message):
            return "Erro de validação: \(message)"
        case .authenticationError(let message):
            return "Erro de autenticação: \(message)"
        case .unknownError(let message):
            return "Erro desconhecido: \(message)"
        }
    }
    
    var recoverySuggestion: String? {
        switch self {
        case .networkError:
            return "Verifique sua conexão com a internet e tente novamente."
        case .dataError:
            return "Tente recarregar os dados."
        case .validationError:
            return "Verifique os dados informados e tente novamente."
        case .authenticationError:
            return "Faça login novamente."
        case .unknownError:
            return "Se o problema persistir, entre em contato com o suporte."
        }
    }
}