//
//  LoginView.swift
//  BiometricLogin
//
//  Created by Erick on 16/07/26.
//

//
//  LoginView.swift
//  BiometricLogin
//

import SwiftUI

struct LoginView: View {
    @EnvironmentObject var authManager: AuthManager

    @State private var email: String = ""
    @State private var password: String = ""
    @State private var goToRegister: Bool = false

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()

                ScrollView {
                    VStack(spacing: 26) {

                        // MARK: Header
                        VStack(spacing: 10) {
                            ZStack {
                                Circle()
                                    .fill(
                                        LinearGradient(colors: [.purple, .blue],
                                                       startPoint: .topLeading,
                                                       endPoint: .bottomTrailing)
                                    )
                                    .frame(width: 78, height: 78)
                                    .shadow(color: .purple.opacity(0.5), radius: 16, y: 8)
                                Image(systemName: "lock.shield.fill")
                                    .font(.system(size: 32))
                                    .foregroundColor(.white)
                            }
                            .padding(.top, 40)

                            Text("Bienvenido de nuevo")
                                .font(.system(size: 26, weight: .bold))
                                .foregroundColor(.white)

                            Text("Inicia sesión para continuar")
                                .font(.system(size: 14))
                                .foregroundColor(.white.opacity(0.6))
                        }

                        if let error = authManager.errorMessage {
                            ErrorBanner(message: error)
                                .padding(.horizontal, 24)
                        }

                        // MARK: Formulario
                        VStack(spacing: 14) {
                            StyledTextField(
                                title: "Correo electrónico",
                                systemImage: "envelope.fill",
                                text: $email,
                                keyboardType: .emailAddress,
                                textContentType: .emailAddress
                            )

                            StyledTextField(
                                title: "Contraseña",
                                systemImage: "lock.fill",
                                text: $password,
                                isSecure: true,
                                textContentType: .password
                            )

                            HStack {
                                Spacer()
                                Button("¿Olvidaste tu contraseña?") {
                                    // Aquí podrías llamar a Auth.auth().sendPasswordReset(withEmail:)
                                }
                                .font(.system(size: 12, weight: .medium))
                                .foregroundColor(.white.opacity(0.7))
                            }

                            PrimaryGradientButton(
                                title: "Iniciar sesión",
                                isLoading: authManager.isLoading
                            ) {
                                Task {
                                    await authManager.signIn(email: email, password: password)
                                }
                            }
                            .padding(.top, 4)
                        }
                        .padding(.horizontal, 24)

                        // MARK: Face ID (solo si está habilitado en este dispositivo)
                        if authManager.isFaceIDLoginEnabled {
                            Button {
                                Task { await authManager.signInWithFaceID() }
                            } label: {
                                VStack(spacing: 6) {
                                    Image(systemName: "faceid")
                                        .font(.system(size: 30))
                                    Text("Entrar con Face ID")
                                        .font(.system(size: 12, weight: .medium))
                                }
                                .foregroundColor(.white.opacity(0.85))
                            }
                        }

                        // MARK: Social
                        VStack(spacing: 14) {
                            OrDivider()

                            SocialButton(title: "Continuar con Google", assetImage: "google_logo") {
                                Task { await authManager.signInWithGoogle() }
                            }

                            SocialButton(title: "Continuar con Apple", systemImage: "apple.logo") {
                                authManager.signInWithApple()
                            }
                        }
                        .padding(.horizontal, 24)

                        // MARK: Ir a registro
                        HStack(spacing: 4) {
                            Text("¿No tienes cuenta?")
                                .foregroundColor(.white.opacity(0.6))
                            Button("Regístrate") {
                                goToRegister = true
                            }
                            .foregroundColor(.white)
                            .fontWeight(.semibold)
                        }
                        .font(.system(size: 14))
                        .padding(.top, 6)
                        .padding(.bottom, 30)
                    }
                }
            }
            .navigationDestination(isPresented: $goToRegister) {
                RegisterView()
            }
            .navigationBarHidden(true)
        }
        .onAppear { authManager.errorMessage = nil }
    }
}

#Preview {
    LoginView().environmentObject(AuthManager.shared)
}
