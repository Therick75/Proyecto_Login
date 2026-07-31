//
//  LoginView.swift
//  BiometricLogin
//
//  Created by Erick on 16/07/26.
//

import SwiftUI

struct LoginView: View {
    @EnvironmentObject var authManager: AuthManager

    @State private var email: String = ""
    @State private var password: String = ""
    @State private var goToRegister: Bool = false
    @State private var enableBiometricLogin: Bool = true
    @State private var localError: String?

    private var biometricLabel: String {
        switch BiometricManager.shared.biometricType {
        case .faceID: return "Face ID"
        case .touchID: return "Touch ID"
        case .none: return "biometría"
        }
    }

    private var isBiometricAvailable: Bool {
        BiometricManager.shared.biometricType != .none
    }

    var body: some View {
        NavigationStack {
            ZStack {
                AppBackground()

                ScrollView {
                    VStack(spacing: 24) {
                        AuthHeader(
                            title: "Iniciar sesión",
                            subtitle: "Accede a tu cuenta de forma segura.",
                            systemImage: "lock.shield"
                        )
                        .padding(.top, 36)

                        if let error = localError ?? authManager.errorMessage {
                            ErrorBanner(message: error)
                        }

                        FormPanel {
                            StyledTextField(
                                title: "Correo electrónico",
                                systemImage: "envelope",
                                text: $email,
                                keyboardType: .emailAddress,
                                textContentType: .emailAddress
                            )

                            StyledTextField(
                                title: "Contraseña",
                                systemImage: "lock",
                                text: $password,
                                isSecure: true,
                                textContentType: .password
                            )

                            if isBiometricAvailable {
                                Toggle(isOn: $enableBiometricLogin) {
                                    Label("Guardar acceso con \(biometricLabel)", systemImage: biometricLabel == "Face ID" ? "faceid" : "touchid")
                                        .font(.system(size: 14, weight: .medium))
                                        .foregroundStyle(AppTheme.text)
                                }
                                .tint(AppTheme.primary)
                            }

                            PrimaryButton(
                                title: "Iniciar sesión",
                                systemImage: "arrow.right",
                                isLoading: authManager.isLoading
                            ) {
                                signIn()
                            }
                        }

                        if authManager.isFaceIDLoginEnabled, isBiometricAvailable {
                            Button {
                                Task { await authManager.signInWithFaceID() }
                            } label: {
                                StatusRow(
                                    title: "Entrar con \(biometricLabel)",
                                    subtitle: authManager.faceIDSavedEmail ?? "Cuenta guardada en este dispositivo",
                                    systemImage: biometricLabel == "Face ID" ? "faceid" : "touchid",
                                    tint: AppTheme.primary
                                )
                                .padding(14)
                                .background(Color.white)
                                .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))
                                .overlay(
                                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                                        .stroke(AppTheme.border, lineWidth: 1)
                                )
                            }
                            .buttonStyle(.plain)
                        }

                        VStack(spacing: 14) {
                            OrDivider()

                            SecondaryButton(title: "Continuar con Google", systemImage: "globe") {
                                Task { await authManager.signInWithGoogle() }
                            }

                            SecondaryButton(title: "Continuar con Apple", systemImage: "apple.logo") {
                                authManager.signInWithApple()
                            }
                        }

                        HStack(spacing: 4) {
                            Text("¿No tienes cuenta?")
                                .foregroundStyle(AppTheme.secondaryText)
                            TextLinkButton(title: "Regístrate") {
                                goToRegister = true
                            }
                        }
                        .font(.system(size: 14))
                        .padding(.bottom, 30)
                    }
                    .padding(.horizontal, 24)
                    .frame(maxWidth: 480)
                    .frame(maxWidth: .infinity)
                }
            }
            .navigationDestination(isPresented: $goToRegister) {
                RegisterView()
            }
            .navigationBarHidden(true)
        }
        .onAppear {
            authManager.errorMessage = nil
            localError = nil
            enableBiometricLogin = isBiometricAvailable
        }
    }

    private func signIn() {
        localError = nil
        let emailTrim = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

        guard isValidEmail(emailTrim) else {
            localError = "Ingresa un correo válido"
            return
        }

        guard !password.isEmpty else {
            localError = "Ingresa tu contraseña"
            return
        }

        Task {
            await authManager.signIn(email: emailTrim, password: password)
            if authManager.errorMessage == nil, enableBiometricLogin, isBiometricAvailable {
                authManager.enableFaceIDLogin(email: emailTrim, password: password)
            }
        }
    }

    private func isValidEmail(_ email: String) -> Bool {
        let regex = "^[A-Z0-9a-z._%+-]+@[A-Za-z0-9.-]+\\.[A-Za-z]{2,}$"
        return NSPredicate(format: "SELF MATCHES %@", regex).evaluate(with: email)
    }
}

#Preview {
    LoginView().environmentObject(AuthManager.shared)
}
