//
//  RegisterView.swift
//  BiometricLogin
//
//  Created by Erick on 16/07/26.
//

//
//  RegisterView.swift
//  BiometricLogin
//

import SwiftUI

struct RegisterView: View {
    @EnvironmentObject var authManager: AuthManager
    @Environment(\.dismiss) var dismiss

    @State private var nombre: String = ""
    @State private var apellido: String = ""
    @State private var email: String = ""
    @State private var password: String = ""
    @State private var confirmPassword: String = ""
    @State private var habilitarFaceID: Bool = true

    @State private var localError: String?

    private var biometricLabel: String {
        BiometricManager.shared.biometricType == .faceID ? "Face ID" : "Touch ID"
    }

    private var isBiometricAvailable: Bool {
        BiometricManager.shared.biometricType != .none
    }

    var body: some View {
        ZStack {
            AppBackground()

            ScrollView {
                VStack(spacing: 22) {

                    VStack(spacing: 8) {
                        Image(systemName: "person.crop.circle.badge.plus")
                            .font(.system(size: 46))
                            .foregroundColor(.white)
                            .padding(.top, 30)

                        Text("Crea tu cuenta")
                            .font(.system(size: 26, weight: .bold))
                            .foregroundColor(.white)

                        Text("Regístrate para empezar")
                            .font(.system(size: 14))
                            .foregroundColor(.white.opacity(0.6))
                    }

                    if let error = localError ?? authManager.errorMessage {
                        ErrorBanner(message: error)
                            .padding(.horizontal, 24)
                    }

                    VStack(spacing: 14) {
                        HStack(spacing: 12) {
                            StyledTextField(title: "Nombre", systemImage: "person.fill", text: $nombre, textContentType: .givenName)
                            StyledTextField(title: "Apellido", systemImage: "person.fill", text: $apellido, textContentType: .familyName)
                        }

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
                            textContentType: .newPassword
                        )

                        StyledTextField(
                            title: "Confirmar contraseña",
                            systemImage: "lock.rotation",
                            text: $confirmPassword,
                            isSecure: true,
                            textContentType: .newPassword
                        )

                        if isBiometricAvailable {
                            Toggle(isOn: $habilitarFaceID) {
                                HStack(spacing: 8) {
                                    Image(systemName: "faceid")
                                    Text("Habilitar inicio de sesión con \(biometricLabel)")
                                        .font(.system(size: 13, weight: .medium))
                                }
                                .foregroundColor(.white.opacity(0.85))
                            }
                            .tint(.purple)
                            .padding(.top, 4)
                        }

                        PrimaryGradientButton(
                            title: "Crear cuenta",
                            isLoading: authManager.isLoading
                        ) {
                            registrar()
                        }
                        .padding(.top, 6)
                    }
                    .padding(.horizontal, 24)

                    HStack(spacing: 4) {
                        Text("¿Ya tienes cuenta?")
                            .foregroundColor(.white.opacity(0.6))
                        Button("Inicia sesión") {
                            dismiss()
                        }
                        .foregroundColor(.white)
                        .fontWeight(.semibold)
                    }
                    .font(.system(size: 14))
                    .padding(.top, 4)
                    .padding(.bottom, 30)
                }
            }
        }
        .navigationBarHidden(true)
        .onAppear {
            authManager.errorMessage = nil
            localError = nil
        }
    }

    // MARK: - Validación + registro

    private func registrar() {
        localError = nil

        let nombreTrim = nombre.trimmingCharacters(in: .whitespaces)
        let apellidoTrim = apellido.trimmingCharacters(in: .whitespaces)
        let emailTrim = email.trimmingCharacters(in: .whitespaces).lowercased()

        guard !nombreTrim.isEmpty, !apellidoTrim.isEmpty else {
            localError = "Ingresa tu nombre y apellido"
            return
        }
        guard isValidEmail(emailTrim) else {
            localError = "Ingresa un correo válido"
            return
        }
        guard password.count >= 6 else {
            localError = "La contraseña debe tener al menos 6 caracteres"
            return
        }
        guard password == confirmPassword else {
            localError = "Las contraseñas no coinciden"
            return
        }

        Task {
            await authManager.register(
                nombre: nombreTrim,
                apellido: apellidoTrim,
                email: emailTrim,
                password: password
            )

            // Si el registro fue exitoso (no hay error) y el usuario quiere Face ID
            if authManager.errorMessage == nil, habilitarFaceID, isBiometricAvailable {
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
    NavigationStack {
        RegisterView().environmentObject(AuthManager.shared)
    }
}
