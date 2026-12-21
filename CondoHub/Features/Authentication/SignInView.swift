//
//  SignInView.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import SwiftUI

struct SignInView: View {
    @EnvironmentObject var authService: AuthService
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var isLoading: Bool = false
    @State private var errorMessage: String?
    
    let onSignInSuccess: () -> Void
    let onSignUp: () -> Void
    
    var body: some View {
        ScrollView {
            VStack(spacing: Spacing.xl) {
                // Header
                VStack(spacing: Spacing.sm) {
                    Text("Bem-vindo de volta")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("Entre para acessar seu condomínio")
                        .font(.body)
                        .foregroundColor(.secondaryText)
                }
                .padding(.top, Spacing.xl)
                
                // Form
                VStack(spacing: Spacing.md) {
                    // Email field
                    VStack(alignment: .leading, spacing: Spacing.xs) {
                        Text("E-mail")
                            .font(.headline)
                            .foregroundColor(.text)
                        
                        TextField("Digite seu e-mail", text: $email)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .textInputAutocapitalization(.never)
                            .keyboardType(.emailAddress)
                            .autocorrectionDisabled()
                            .accessibilityIdentifier("signIn.email")
                    }
                    
                    // Password field
                    VStack(alignment: .leading, spacing: Spacing.xs) {
                        Text("Senha")
                            .font(.headline)
                            .foregroundColor(.text)
                        
                        SecureField("Digite sua senha", text: $password)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .accessibilityIdentifier("signIn.password")
                    }
                    
                    // Forgot password link
                    HStack {
                        Spacer()
                        Button("Esqueci minha senha") {
                            // Handle forgot password
                        }
                        .font(.caption)
                        .foregroundColor(.brandBlue)
                    }
                    
                    // Error message
                    if let errorMessage = errorMessage {
                        Text(errorMessage)
                            .font(.caption)
                            .foregroundColor(.brandRed)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    
                    // Sign in button
                    PrimaryButton(
                        title: "Entrar",
                        action: handleSignIn,
                        isLoading: isLoading
                    )
                    .accessibilityIdentifier("signIn.submit")
                }
                
                // Sign up link
                VStack(spacing: Spacing.sm) {
                    Text("Não tem uma conta?")
                        .font(.body)
                        .foregroundColor(.secondaryText)
                    
                    Button("Criar conta") {
                        onSignUp()
                    }
                    .font(.headline)
                    .foregroundColor(.brandBlue)
                }
                
                Spacer()
            }
            .padding(Spacing.xl)
        }
        .background(Color.background)
    }
    
    private func handleSignIn() {
        isLoading = true
        errorMessage = nil
        
        Task {
            do {
                _ = try await authService.signIn(email: email, password: password)
                isLoading = false
                onSignInSuccess()
            } catch let apiError as APIError {
                isLoading = false
                if case .unauthorized = apiError {
                    errorMessage = "Credenciais inválidas. Tente novamente."
                } else {
                    errorMessage = apiError.errorDescription ?? "Credenciais inválidas. Tente novamente."
                }
            } catch {
                isLoading = false
                errorMessage = "Credenciais inválidas. Tente novamente."
            }
        }
    }
}

#Preview {
    SignInView(
        onSignInSuccess: {},
        onSignUp: {}
    )
    .environmentObject(MockAuthService() as AuthService)
}
