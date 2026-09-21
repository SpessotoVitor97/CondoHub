//
//  PhoneVerificationView.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import SwiftUI

struct PhoneVerificationView: View {
    @State private var verificationCode: String = ""
    @State private var isLoading: Bool = false
    @State private var countdown: Int = 60
    @State private var canResend: Bool = false
    
    let onSuccess: () -> Void
    
    var body: some View {
        ScrollView {
            VStack(spacing: Spacing.xl) {
                // Header
                VStack(spacing: Spacing.sm) {
                    Text("Verifique seu telefone")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("Enviamos um código para seu número")
                        .font(.body)
                        .foregroundColor(.secondaryText)
                }
                .padding(.top, Spacing.xl)
                
                // Verification code input
                VStack(spacing: Spacing.md) {
                    HStack(spacing: Spacing.sm) {
                        ForEach(0..<6, id: \.self) { index in
                            if index < verificationCode.count {
                                let char = verificationCode[verificationCode.index(verificationCode.startIndex, offsetBy: index)]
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
                    
                    // Resend code button
                    VStack(spacing: Spacing.xs) {
                        if canResend {
                            Button("Reenviar código") {
                                handleResend()
                            }
                            .font(.caption)
                            .foregroundColor(.brandBlue)
                        } else {
                            Text("Reenviar em \(countdown)s")
                                .font(.caption)
                                .foregroundColor(.secondaryText)
                        }
                    }
                    
                    // Verify button
                    PrimaryButton(
                        title: "Verificar",
                        action: handleVerify,
                        isLoading: isLoading
                    )
                    .disabled(verificationCode.count != 6)
                }
                
                Spacer()
            }
            .padding(Spacing.xl)
        }
        .background(Color.background)
        .onAppear {
            startCountdown()
        }
    }
    
    private func handleVerify() {
        isLoading = true
        
        // Simulate verification
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            isLoading = false
            onSuccess()
        }
    }
    
    private func handleResend() {
        countdown = 60
        canResend = false
        startCountdown()
    }
    
    private func startCountdown() {
        Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { timer in
            if countdown > 0 {
                countdown -= 1
            } else {
                canResend = true
                timer.invalidate()
            }
        }
    }
}

#Preview {
    PhoneVerificationView(onSuccess: {})
}
