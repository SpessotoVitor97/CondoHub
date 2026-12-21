//
//  SignUpView.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import SwiftUI

struct SignUpView: View {
    @EnvironmentObject var authService: AuthService
    @State private var name: String = ""
    @State private var email: String = ""
    @State private var phone: String = ""
    @State private var password: String = ""
    @State private var confirmPassword: String = ""
    @State private var isLoading: Bool = false
    @State private var errorMessage: String?
    
    let onSignUpSuccess: () -> Void
    let onSignIn: () -> Void
    
    var body: some View {
        ScrollView {
            VStack(spacing: Spacing.xl) {
                // Header
                VStack(spacing: Spacing.sm) {
                    Text("Criar conta")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("Cadastre-se para acessar seu condomínio")
                        .font(.body)
                        .foregroundColor(.secondaryText)
                }
                .padding(.top, Spacing.xl)
                
                // Form
                VStack(spacing: Spacing.md) {
                    // Name field
                    VStack(alignment: .leading, spacing: Spacing.xs) {
                        Text("Nome completo")
                            .font(.headline)
                            .foregroundColor(.text)
                        
                        TextField("Digite seu nome", text: $name)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .textInputAutocapitalization(.words)
                    }
                    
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
                    }
                    
                    // Phone field
                    VStack(alignment: .leading, spacing: Spacing.xs) {
                        Text("Telefone")
                            .font(.headline)
                            .foregroundColor(.text)
                        
                        TextField("Digite seu telefone", text: $phone)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .keyboardType(.phonePad)
                    }
                    
                    // Password field
                    VStack(alignment: .leading, spacing: Spacing.xs) {
                        Text("Senha")
                            .font(.headline)
                            .foregroundColor(.text)
                        
                        SecureField("Digite sua senha", text: $password)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                    }
                    
                    // Confirm password field
                    VStack(alignment: .leading, spacing: Spacing.xs) {
                        Text("Confirmar senha")
                            .font(.headline)
                            .foregroundColor(.text)
                        
                        SecureField("Confirme sua senha", text: $confirmPassword)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                    }
                    
                    // Error message
                    if let errorMessage = errorMessage {
                        Text(errorMessage)
                            .font(.caption)
                            .foregroundColor(.brandRed)
                            .frame(maxWidth: .infinity, alignment: .leading)
                    }
                    
                    // Sign up button
                    PrimaryButton(
                        title: "Criar conta",
                        action: handleSignUp,
                        isLoading: isLoading
                    )
                }
                
                // Sign in link
                VStack(spacing: Spacing.sm) {
                    Text("Já tem uma conta?")
                        .font(.body)
                        .foregroundColor(.secondaryText)
                    
                    Button("Entrar") {
                        onSignIn()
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
    
    private func handleSignUp() {
        isLoading = true
        errorMessage = nil
        
        // Validation
        guard !name.isEmpty else {
            errorMessage = "Por favor, digite seu nome."
            isLoading = false
            return
        }
        
        guard !email.isEmpty else {
            errorMessage = "Por favor, digite seu e-mail."
            isLoading = false
            return
        }
        
        guard !phone.isEmpty else {
            errorMessage = "Por favor, digite seu telefone."
            isLoading = false
            return
        }
        
        guard password.count >= 6 else {
            errorMessage = "A senha deve ter pelo menos 6 caracteres."
            isLoading = false
            return
        }
        
        guard password == confirmPassword else {
            errorMessage = "As senhas não coincidem."
            isLoading = false
            return
        }
        
        Task {
            do {
                _ = try await authService.signUp(name: name, email: email, phone: phone, password: password)
                isLoading = false
                onSignUpSuccess()
            } catch let apiError as APIError {
                isLoading = false
                errorMessage = apiError.errorDescription ?? "Erro ao criar conta. Tente novamente."
            } catch {
                isLoading = false
                errorMessage = "Erro ao criar conta. Tente novamente."
            }
        }
    }
}

#Preview {
    SignUpView(
        onSignUpSuccess: {},
        onSignIn: {}
    )
    .environmentObject(MockAuthService() as AuthService)
}
