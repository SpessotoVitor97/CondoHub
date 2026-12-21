//
//  APIError.swift
//  CondoHub
//

import Foundation

enum APIError: Error, LocalizedError, Equatable {
    case invalidURL
    case unauthorized(String?)
    case forbidden(String?)
    case notFound(String?)
    case conflict(String?)
    case validationError(String?)
    case httpError(statusCode: Int, message: String?)
    case decodingError(String)
    case networkError(String)

    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Endereço do servidor inválido."
        case .unauthorized(let message):
            return message ?? "Sessão expirada ou credenciais inválidas."
        case .forbidden(let message):
            return message ?? "Você não tem permissão para realizar esta ação."
        case .notFound(let message):
            return message ?? "Recurso não encontrado."
        case .conflict(let message):
            return message ?? "Conflito com um registro existente."
        case .validationError(let message):
            return message ?? "Os dados informados são inválidos."
        case .httpError(let statusCode, let message):
            return message ?? "Erro do servidor (HTTP \(statusCode))."
        case .decodingError(let details):
            return "Não foi possível interpretar a resposta do servidor: \(details)"
        case .networkError(let details):
            return "Não foi possível conectar ao servidor: \(details)"
        }
    }

    func toAppError() -> AppError {
        switch self {
        case .unauthorized(let message):
            return .authenticationError(message ?? errorDescription ?? "Sessão expirada.")
        case .validationError(let message):
            return .validationError(message ?? errorDescription ?? "Dados inválidos.")
        case .networkError:
            return .networkError(errorDescription ?? "Erro de conexão.")
        case .decodingError:
            return .dataError(errorDescription ?? "Erro ao ler dados.")
        case .invalidURL, .forbidden, .notFound, .conflict, .httpError:
            return .dataError(errorDescription ?? "Erro ao processar a solicitação.")
        }
    }
}
