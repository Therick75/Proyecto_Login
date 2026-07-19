//
//  CustomComponents.swift
//  BiometricLogin
//
//  Created by Erick on 16/07/26.
//

//
//  CustomComponents.swift
//  BiometricLogin
//
//  Componentes de UI reutilizables para mantener una identidad visual
//  consistente y llamativa en Login y Registro.
//

import SwiftUI

// MARK: - Paleta / Fondo llamativo

struct AppBackground: View {
    var body: some View {
        LinearGradient(
            colors: [
                Color(red: 0.11, green: 0.11, blue: 0.24),
                Color(red: 0.29, green: 0.13, blue: 0.42),
                Color(red: 0.05, green: 0.4, blue: 0.5)
            ],
            startPoint: .topLeading,
            endPoint: .bottomTrailing
        )
        .ignoresSafeArea()
        .overlay(
            Circle()
                .fill(Color.white.opacity(0.05))
                .frame(width: 300, height: 300)
                .blur(radius: 40)
                .offset(x: -140, y: -300)
        )
        .overlay(
            Circle()
                .fill(Color.purple.opacity(0.15))
                .frame(width: 260, height: 260)
                .blur(radius: 50)
                .offset(x: 160, y: 340)
        )
    }
}

// MARK: - TextField estilizado

struct StyledTextField: View {
    let title: String
    let systemImage: String
    @Binding var text: String
    var isSecure: Bool = false
    var keyboardType: UIKeyboardType = .default
    var textContentType: UITextContentType? = nil

    @State private var showPassword: Bool = false

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: systemImage)
                .foregroundColor(.white.opacity(0.7))
                .frame(width: 20)

            Group {
                if isSecure && !showPassword {
                    SecureField("", text: $text, prompt: placeholder)
                } else {
                    TextField("", text: $text, prompt: placeholder)
                }
            }
            .keyboardType(keyboardType)
            .textContentType(textContentType)
            .autocapitalization(.none)
            .disableAutocorrection(true)
            .foregroundColor(.white)

            if isSecure {
                Button {
                    showPassword.toggle()
                } label: {
                    Image(systemName: showPassword ? "eye.slash.fill" : "eye.fill")
                        .foregroundColor(.white.opacity(0.6))
                }
            }
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 14)
        .background(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .fill(Color.white.opacity(0.08))
        )
        .overlay(
            RoundedRectangle(cornerRadius: 14, style: .continuous)
                .stroke(Color.white.opacity(0.15), lineWidth: 1)
        )
    }

    private var placeholder: Text {
        Text(title).foregroundColor(.white.opacity(0.45))
    }
}

// MARK: - Botón primario (degradado)

struct PrimaryGradientButton: View {
    let title: String
    var isLoading: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            ZStack {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(
                        LinearGradient(
                            colors: [Color(red: 0.45, green: 0.28, blue: 0.95), Color(red: 0.2, green: 0.6, blue: 0.95)],
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .shadow(color: Color.purple.opacity(0.4), radius: 12, x: 0, y: 8)

                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    Text(title)
                        .font(.system(size: 16, weight: .semibold))
                        .foregroundColor(.white)
                }
            }
        }
        .frame(height: 54)
        .disabled(isLoading)
    }
}

// MARK: - Botón social (Google / Apple)

struct SocialButton: View {
    let title: String
    let systemImage: String?
    let assetImage: String?
    let action: () -> Void

    init(title: String, systemImage: String? = nil, assetImage: String? = nil, action: @escaping () -> Void) {
        self.title = title
        self.systemImage = systemImage
        self.assetImage = assetImage
        self.action = action
    }

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                if let systemImage {
                    Image(systemName: systemImage)
                        .font(.system(size: 16, weight: .semibold))
                } else if let assetImage {
                    Image(assetImage)
                        .resizable()
                        .frame(width: 18, height: 18)
                }
                Text(title)
                    .font(.system(size: 15, weight: .medium))
            }
            .foregroundColor(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 50)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(Color.white.opacity(0.08))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(Color.white.opacity(0.18), lineWidth: 1)
            )
        }
    }
}

// MARK: - Separador "o continúa con"

struct OrDivider: View {
    var body: some View {
        HStack {
            Rectangle().fill(Color.white.opacity(0.15)).frame(height: 1)
            Text("o continúa con")
                .font(.system(size: 12))
                .foregroundColor(.white.opacity(0.5))
                .fixedSize()
            Rectangle().fill(Color.white.opacity(0.15)).frame(height: 1)
        }
    }
}

// MARK: - Banner de error

struct ErrorBanner: View {
    let message: String

    var body: some View {
        HStack(spacing: 8) {
            Image(systemName: "exclamationmark.triangle.fill")
            Text(message)
                .font(.system(size: 13, weight: .medium))
                .fixedSize(horizontal: false, vertical: true)
            Spacer()
        }
        .foregroundColor(.white)
        .padding(12)
        .background(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color.red.opacity(0.35))
        )
    }
}
