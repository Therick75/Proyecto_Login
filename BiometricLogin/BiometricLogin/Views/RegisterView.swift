//
//  RegisterView.swift
//  BiometricLogin
//
//  Created by Erick on 16/07/26.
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
    @State private var habilitarBiometria: Bool = true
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
        ZStack {
            AppBackground()

            ScrollView {
                VStack(spacing: 24) {
                    AuthHeader(
                        title: "Crear cuenta",
                        subtitle: "Completa tus datos para configurar tu acceso.",
                        systemImage: "person.badge.plus"
                    )
                    .padding(.top, 36)

                    if let error = localError ?? authManager.errorMessage {
                        ErrorBanner(message: error)
                    }

                    FormPanel {
                        HStack(alignment: .top, spacing: 12) {
                            StyledTextField(title: "Nombre", systemImage: "person", text: $nombre, textContentType: .givenName)
                            StyledTextField(title: "Apellido", systemImage: "person", text: $apellido, textContentType: .familyName)
                        }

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
                            textContentType: .newPassword
                        )

                        StyledTextField(
                            title: "Confirmar contraseña",
                            systemImage: "checkmark.shield",
                            text: $confirmPassword,
                            isSecure: true,
                            textContentType: .newPassword
                        )

                        if isBiometricAvailable {
                            Toggle(isOn: $habilitarBiometria) {
                                Label("Activar \(biometricLabel)", systemImage: biometricLabel == "Face ID" ? "faceid" : "touchid")
                                    .font(.system(size: 14, weight: .medium))
                                    .foregroundStyle(AppTheme.text)
                            }
                            .tint(AppTheme.primary)
                        }

                        PrimaryButton(
                            title: "Crear cuenta",
                            systemImage: "checkmark",
                            isLoading: authManager.isLoading
                        ) {
                            registrar()
                        }
                    }

                    HStack(spacing: 4) {
                        Text("¿Ya tienes cuenta?")
                            .foregroundStyle(AppTheme.secondaryText)
                        TextLinkButton(title: "Inicia sesión") {
                            dismiss()
                        }
                    }
                    .font(.system(size: 14))
                    .padding(.bottom, 30)
                }
                .padding(.horizontal, 24)
                .frame(maxWidth: 520)
                .frame(maxWidth: .infinity)
            }
        }
        .navigationBarBackButtonHidden(true)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) {
                Button {
                    dismiss()
                } label: {
                    Image(systemName: "chevron.left")
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundStyle(AppTheme.primary)
                        .frame(width: 36, height: 36)
                }
                .accessibilityLabel("Volver")
            }
        }
        .onAppear {
            authManager.errorMessage = nil
            localError = nil
            habilitarBiometria = isBiometricAvailable
        }
    }

    private func registrar() {
        localError = nil

        let nombreTrim = nombre.trimmingCharacters(in: .whitespacesAndNewlines)
        let apellidoTrim = apellido.trimmingCharacters(in: .whitespacesAndNewlines)
        let emailTrim = email.trimmingCharacters(in: .whitespacesAndNewlines).lowercased()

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

            if authManager.errorMessage == nil, habilitarBiometria, isBiometricAvailable {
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
