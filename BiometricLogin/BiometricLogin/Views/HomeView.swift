//
//  HomeView.swift
//  BiometricLogin
//
//  Created by Erick on 16/07/26.
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject var authManager: AuthManager

    private var displayName: String {
        authManager.userProfile?.nombreCompleto.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty == false
        ? authManager.userProfile?.nombreCompleto ?? "Usuario"
        : authManager.currentUser?.displayName ?? "Usuario"
    }

    private var biometricLabel: String {
        switch BiometricManager.shared.biometricType {
        case .faceID: return "Face ID"
        case .touchID: return "Touch ID"
        case .none: return "Biometría"
        }
    }

    var body: some View {
        ZStack {
            AppBackground()

            ScrollView {
                VStack(spacing: 24) {
                    header
                        .padding(.top, 36)

                    FormPanel {
                        StatusRow(
                            title: "Sesión activa",
                            subtitle: authManager.currentUser?.email ?? "Cuenta autenticada",
                            systemImage: "checkmark.seal.fill",
                            tint: AppTheme.accent
                        )

                        Divider()

                        if BiometricManager.shared.biometricType != .none {
                            StatusRow(
                                title: authManager.isFaceIDLoginEnabled ? "\(biometricLabel) activado" : "\(biometricLabel) no configurado",
                                subtitle: authManager.isFaceIDLoginEnabled ? "Podrás entrar rápido desde este dispositivo." : "Actívalo al iniciar sesión con correo y contraseña.",
                                systemImage: biometricLabel == "Face ID" ? "faceid" : "touchid",
                                tint: authManager.isFaceIDLoginEnabled ? AppTheme.primary : AppTheme.secondaryText
                            )
                        } else {
                            StatusRow(
                                title: "Biometría no disponible",
                                subtitle: "Este dispositivo no reporta Face ID ni Touch ID para la app.",
                                systemImage: "lock.slash",
                                tint: AppTheme.secondaryText
                            )
                        }
                    }

                    PrimaryButton(title: "Cerrar sesión", systemImage: "rectangle.portrait.and.arrow.right") {
                        authManager.signOut()
                    }
                    .padding(.top, 8)

                    Spacer(minLength: 24)
                }
                .padding(.horizontal, 24)
                .frame(maxWidth: 520)
                .frame(maxWidth: .infinity)
            }
        }
    }

    private var header: some View {
        VStack(alignment: .leading, spacing: 20) {
            Text("Inicio")
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(AppTheme.secondaryText)

            HStack(alignment: .center, spacing: 16) {
                ZStack {
                    RoundedRectangle(cornerRadius: 8, style: .continuous)
                        .fill(AppTheme.primary)
                        .frame(width: 64, height: 64)

                    Text(initials)
                        .font(.system(size: 24, weight: .bold))
                        .foregroundStyle(.white)
                }
                .accessibilityHidden(true)

                VStack(alignment: .leading, spacing: 5) {
                    Text(displayName)
                        .font(.system(size: 26, weight: .bold))
                        .foregroundStyle(AppTheme.text)
                        .lineLimit(2)
                        .minimumScaleFactor(0.85)

                    Text("Tu cuenta está protegida")
                        .font(.system(size: 15))
                        .foregroundStyle(AppTheme.secondaryText)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var initials: String {
        let parts = displayName.split(separator: " ")
        let first = parts.first?.first.map(String.init) ?? "U"
        let second = parts.dropFirst().first?.first.map(String.init) ?? ""
        return (first + second).uppercased()
    }
}

#Preview {
    HomeView().environmentObject(AuthManager.shared)
}
