//
//  HomeView.swift
//  BiometricLogin
//
//  Created by Erick on 16/07/26.
//

//
//  HomeView.swift
//  BiometricLogin
//

import SwiftUI

struct HomeView: View {
    @EnvironmentObject var authManager: AuthManager
    @State private var faceIDOn: Bool = false

    var body: some View {
        ZStack {
            AppBackground()

            VStack(spacing: 24) {
                Spacer()

                ZStack {
                    Circle()
                        .fill(LinearGradient(colors: [.purple, .blue], startPoint: .top, endPoint: .bottom))
                        .frame(width: 96, height: 96)
                        .shadow(color: .purple.opacity(0.5), radius: 20, y: 10)

                    Text(initials)
                        .font(.system(size: 32, weight: .bold))
                        .foregroundColor(.white)
                }

                VStack(spacing: 4) {
                    Text(authManager.userProfile?.nombreCompleto ?? authManager.currentUser?.displayName ?? "Usuario")
                        .font(.system(size: 22, weight: .bold))
                        .foregroundColor(.white)

                    Text(authManager.currentUser?.email ?? "")
                        .font(.system(size: 14))
                        .foregroundColor(.white.opacity(0.6))
                }

                if BiometricManager.shared.biometricType != .none {
                    VStack(spacing: 10) {
                        Toggle(isOn: $faceIDOn) {
                            HStack(spacing: 8) {
                                Image(systemName: "faceid")
                                Text("Inicio de sesión con Face ID")
                                    .font(.system(size: 14, weight: .medium))
                            }
                            .foregroundColor(.white)
                        }
                        .tint(.purple)
                        .padding(16)
                        .background(
                            RoundedRectangle(cornerRadius: 14)
                                .fill(Color.white.opacity(0.08))
                        )
                        .onChange(of: faceIDOn) { _, newValue in
                            if newValue, let email = authManager.currentUser?.email {
                                // Nota: para asociar Face ID de forma segura fuera del flujo
                                // de registro, idealmente se le pide reingresar su password.
                                // Aquí se asume que ya se guardó durante login/registro.
                                _ = email
                            } else {
                                authManager.disableFaceIDLogin()
                            }
                        }
                    }
                    .padding(.horizontal, 24)
                    .padding(.top, 10)
                }

                Spacer()

                Button {
                    authManager.signOut()
                } label: {
                    HStack {
                        Image(systemName: "rectangle.portrait.and.arrow.right")
                        Text("Cerrar sesión")
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .frame(height: 50)
                    .background(
                        RoundedRectangle(cornerRadius: 14)
                            .fill(Color.red.opacity(0.35))
                    )
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 30)
            }
        }
        .onAppear {
            faceIDOn = authManager.isFaceIDLoginEnabled
        }
    }

    private var initials: String {
        let nombre = authManager.userProfile?.nombre ?? authManager.currentUser?.displayName ?? "U"
        return String(nombre.prefix(1)).uppercased()
    }
}

#Preview {
    HomeView().environmentObject(AuthManager.shared)
}
