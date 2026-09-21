//
//  ApartmentIdentificationView.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import SwiftUI

struct ApartmentIdentificationView: View {
    @State private var apartmentNumber: String = ""
    @State private var building: String = ""
    @State private var isLoading: Bool = false
    
    let onContinue: () -> Void
    
    var body: some View {
        ScrollView {
            VStack(spacing: Spacing.xl) {
                // Header
                VStack(spacing: Spacing.sm) {
                    Text("Identifique seu apartamento")
                        .font(.title2)
                        .fontWeight(.bold)
                    
                    Text("Informe os dados do seu apartamento")
                        .font(.body)
                        .foregroundColor(.secondaryText)
                }
                .padding(.top, Spacing.xl)
                
                // Form
                VStack(spacing: Spacing.md) {
                    // Building field
                    VStack(alignment: .leading, spacing: Spacing.xs) {
                        Text("Torre/Prédio")
                            .font(.headline)
                            .foregroundColor(.text)
                        
                        TextField("Ex: Torre A", text: $building)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .textInputAutocapitalization(.words)
                    }
                    
                    // Apartment number field
                    VStack(alignment: .leading, spacing: Spacing.xs) {
                        Text("Número do apartamento")
                            .font(.headline)
                            .foregroundColor(.text)
                        
                        TextField("Ex: 1204", text: $apartmentNumber)
                            .textFieldStyle(RoundedBorderTextFieldStyle())
                            .keyboardType(.numberPad)
                    }
                    
                    // Continue button
                    PrimaryButton(
                        title: "Continuar",
                        action: handleContinue,
                        isLoading: isLoading
                    )
                }
                
                Spacer()
            }
            .padding(Spacing.xl)
        }
        .background(Color.background)
    }
    
    private func handleContinue() {
        isLoading = true
        
        // Validation
        guard !building.isEmpty else {
            isLoading = false
            return
        }
        
        guard !apartmentNumber.isEmpty else {
            isLoading = false
            return
        }
        
        // Simulate API call
        DispatchQueue.main.asyncAfter(deadline: .now() + 1) {
            isLoading = false
            onContinue()
        }
    }
}

#Preview {
    ApartmentIdentificationView(onContinue: {})
}
