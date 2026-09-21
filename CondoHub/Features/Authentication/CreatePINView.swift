//
//  CreatePINView.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import SwiftUI

struct CreatePINView: View {
    @EnvironmentObject var authService: MockAuthService
    @State private var pin: String = ""
    @State private var confirmPin: String = ""
    @State private var errorMessage: String?
    @State private var step: PinStep = .create
    
    enum PinStep {
        case create
        case confirm
    }
    
    let onSuccess: () -> Void
    
    var body: some View {
        VStack(spacing: Spacing.xl) {
            // Header
            VStack(spacing: Spacing.sm) {
                Text(step == .create ? "Crie seu PIN" : "Confirme seu PIN")
                    .font(.title2)
                    .fontWeight(.bold)
                
                Text(step == .create ? "Digite um PIN de 4 dígitos" : "Digite o PIN novamente")
                    .font(.body)
                    .foregroundColor(.secondaryText)
            }
            .padding(.top, Spacing.xl)
            
            // PIN input
            VStack(spacing: Spacing.md) {
                HStack(spacing: Spacing.sm) {
                    ForEach(0..<4, id: \.self) { index in
                        let currentPin = step == .create ? pin : confirmPin
                        if index < currentPin.count {
                            let char = currentPin[currentPin.index(currentPin.startIndex, offsetBy: index)]
                            Text(String(char))
                                .font(.title)
                                .fontWeight(.bold)
                                .frame(width: 50, height: 60)
                                .background(Color.secondaryBackground)
                                .cornerRadius(CornerRadius.md)
                        } else {
                            Text("")
                                .font(.title)
                                .fontWeight(.bold)
                                .frame(width: 50, height: 60)
                                .background(Color.secondaryBackground)
                                .cornerRadius(CornerRadius.md)
                        }
                    }
                }
                
                // Error message
                if let errorMessage = errorMessage {
                    Text(errorMessage)
                        .font(.caption)
                        .foregroundColor(.brandRed)
                }
                
                // Number pad
                VStack(spacing: Spacing.sm) {
                    ForEach(0..<3) { row in
                        HStack(spacing: Spacing.sm) {
                            ForEach(0..<3) { col in
                                let number = row * 3 + col + 1
                                Button("\(number)") {
                                    handleNumberInput("\(number)")
                                }
                                .font(.title2)
                                .fontWeight(.semibold)
                                .frame(width: 70, height: 70)
                                .background(Color.secondaryBackground)
                                .cornerRadius(CornerRadius.lg)
                            }
                        }
                    }
                    
                    HStack(spacing: Spacing.sm) {
                        Button("") {
                            // Empty button for spacing
                        }
                        .frame(width: 70, height: 70)
                        .disabled(true)
                        
                        Button("0") {
                            handleNumberInput("0")
                        }
                        .font(.title2)
                        .fontWeight(.semibold)
                        .frame(width: 70, height: 70)
                        .background(Color.secondaryBackground)
                        .cornerRadius(CornerRadius.lg)
                        
                        Button {
                            handleDelete()
                        } label: {
                            Image(systemName: "delete.left")
                                .font(.title2)
                        }
                        .frame(width: 70, height: 70)
                        .background(Color.secondaryBackground)
                        .cornerRadius(CornerRadius.lg)
                    }
                }
            }
            
            Spacer()
        }
        .padding(Spacing.xl)
        .background(Color.background)
    }
    
    private func handleNumberInput(_ number: String) {
        errorMessage = nil
        
        if step == .create {
            if pin.count < 4 {
                pin += number
                
                if pin.count == 4 {
                    step = .confirm
                }
            }
        } else {
            if confirmPin.count < 4 {
                confirmPin += number
                
                if confirmPin.count == 4 {
                    if pin == confirmPin {
                        Task {
                            try? await authService.setPIN(pin)
                            onSuccess()
                        }
                    } else {
                        errorMessage = "Os PINs não coincidem"
                        confirmPin = ""
                        step = .create
                    }
                }
            }
        }
    }
    
    private func handleDelete() {
        errorMessage = nil
        if step == .create {
            if !pin.isEmpty {
                pin.removeLast()
            }
        } else {
            if !confirmPin.isEmpty {
                confirmPin.removeLast()
            } else {
                step = .create
            }
        }
    }
}

#Preview {
    CreatePINView(onSuccess: {})
        .environmentObject(MockAuthService())
}
