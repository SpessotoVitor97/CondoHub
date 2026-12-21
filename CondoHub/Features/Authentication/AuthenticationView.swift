//
//  AuthenticationView.swift
//  CondoHub
//
//  Created by Vitor Spessoto on 09/09/26.
//

import SwiftUI

struct AuthenticationView: View {
    @EnvironmentObject var authService: AuthService
    @State private var currentScreen: AuthScreen = .welcome
    
    enum AuthScreen {
        case welcome
        case signIn
        case signUp
        case apartmentIdentification
        case phoneVerification
        case createPIN
        case faceIDSetup
        case notificationPermission
    }
    
    var body: some View {
        Group {
            switch currentScreen {
            case .welcome:
                WelcomeView(onContinue: {
                    currentScreen = .signIn
                })
            case .signIn:
                SignInView(onSignInSuccess: {
                    currentScreen = .notificationPermission
                }, onSignUp: {
                    currentScreen = .signUp
                })
            case .signUp:
                SignUpView(onSignUpSuccess: {
                    currentScreen = .apartmentIdentification
                }, onSignIn: {
                    currentScreen = .signIn
                })
            case .apartmentIdentification:
                ApartmentIdentificationView(onContinue: {
                    currentScreen = .phoneVerification
                })
            case .phoneVerification:
                PhoneVerificationView(onSuccess: {
                    currentScreen = .createPIN
                })
            case .createPIN:
                CreatePINView(onSuccess: {
                    currentScreen = .faceIDSetup
                })
            case .faceIDSetup:
                FaceIDSetupView(onComplete: {
                    currentScreen = .notificationPermission
                }, onSkip: {
                    currentScreen = .notificationPermission
                })
            case .notificationPermission:
                NotificationPermissionView(onComplete: {
                    // Navigation is handled by AppView
                    authService.completeAuthentication()
                })
            }
        }
        .onChange(of: authService.currentUser?.id) { _, newUserId in
            if newUserId == nil,
               currentScreen != .welcome,
               currentScreen != .signIn,
               currentScreen != .signUp {
                currentScreen = .signIn
            }
        }
    }
}

#Preview {
    AuthenticationView()
        .environmentObject(MockAuthService() as AuthService)
}
