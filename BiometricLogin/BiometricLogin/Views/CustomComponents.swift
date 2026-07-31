//
//  CustomComponents.swift
//  BiometricLogin
//
//  Created by Erick on 16/07/26.
//

import SwiftUI

// MARK: - Design System

enum AppTheme {
    static let background = Color(red: 0.97, green: 0.98, blue: 1.00)
    static let surface = Color.white
    static let primary = Color(red: 0.08, green: 0.12, blue: 0.22)
    static let primaryPressed = Color(red: 0.04, green: 0.07, blue: 0.14)
    static let accent = Color(red: 0.00, green: 0.55, blue: 0.49)
    static let accentSoft = Color(red: 0.85, green: 0.98, blue: 0.95)
    static let support = Color(red: 0.97, green: 0.66, blue: 0.26)
    static let supportSoft = Color(red: 1.00, green: 0.95, blue: 0.86)
    static let text = Color(red: 0.08, green: 0.09, blue: 0.12)
    static let secondaryText = Color(red: 0.42, green: 0.46, blue: 0.54)
    static let placeholder = Color(red: 0.60, green: 0.65, blue: 0.73)
    static let border = Color(red: 0.86, green: 0.89, blue: 0.94)
    static let fieldBackground = Color(red: 0.98, green: 0.99, blue: 1.00)
    static let danger = Color(red: 0.78, green: 0.13, blue: 0.18)
    static let dangerBackground = Color(red: 1.00, green: 0.93, blue: 0.93)

    static let primaryGradient = LinearGradient(
        colors: [primary, Color(red: 0.05, green: 0.35, blue: 0.47), accent],
        startPoint: .leading,
        endPoint: .trailing
    )
}

struct AppBackground: View {
    var body: some View {
        ZStack {
            LinearGradient(
                colors: [
                    Color(red: 0.94, green: 0.98, blue: 1.00),
                    AppTheme.background,
                    Color(red: 1.00, green: 0.97, blue: 0.92)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            VStack(spacing: 0) {
                Rectangle()
                    .fill(AppTheme.accent.opacity(0.10))
                    .frame(height: 170)
                Spacer()
                Rectangle()
                    .fill(AppTheme.support.opacity(0.08))
                    .frame(height: 120)
            }
        }
        .ignoresSafeArea()
    }
}

struct AuthHeader: View {
    let title: String
    let subtitle: String
    let systemImage: String

    var body: some View {
        VStack(spacing: 16) {
            ZStack {
                RoundedRectangle(cornerRadius: 18, style: .continuous)
                    .fill(AppTheme.primaryGradient)
                    .frame(width: 76, height: 76)
                    .shadow(color: AppTheme.accent.opacity(0.28), radius: 18, x: 0, y: 10)

                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(Color.white.opacity(0.34), lineWidth: 1)
                    .frame(width: 64, height: 64)

                Image(systemName: systemImage)
                    .font(.system(size: 31, weight: .semibold))
                    .foregroundStyle(.white)
            }
            .accessibilityHidden(true)

            VStack(spacing: 7) {
                Text(title)
                    .font(.system(size: 31, weight: .bold))
                    .foregroundStyle(AppTheme.text)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)

                Text(subtitle)
                    .font(.system(size: 16, weight: .medium))
                    .foregroundStyle(AppTheme.secondaryText)
                    .multilineTextAlignment(.center)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .frame(maxWidth: .infinity, alignment: .center)
    }
}

struct FormPanel<Content: View>: View {
    @ViewBuilder let content: Content

    var body: some View {
        VStack(spacing: 18) {
            content
        }
        .padding(20)
        .background(AppTheme.surface)
        .clipShape(RoundedRectangle(cornerRadius: 16, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 16, style: .continuous)
                .stroke(Color.white.opacity(0.72), lineWidth: 1)
        )
        .shadow(color: AppTheme.primary.opacity(0.08), radius: 24, x: 0, y: 12)
    }
}

struct StyledTextField: View {
    let title: String
    let systemImage: String
    @Binding var text: String
    var isSecure: Bool = false
    var keyboardType: UIKeyboardType = .default
    var textContentType: UITextContentType? = nil

    @State private var showPassword: Bool = false
    @FocusState private var isFocused: Bool

    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text(title)
                .font(.system(size: 13, weight: .semibold))
                .foregroundStyle(AppTheme.text)

            HStack(spacing: 12) {
                Image(systemName: systemImage)
                    .font(.system(size: 15, weight: .semibold))
                    .foregroundStyle(isFocused ? AppTheme.accent : AppTheme.secondaryText)
                    .frame(width: 22, height: 22)
                    .background((isFocused ? AppTheme.accentSoft : Color.clear))
                    .clipShape(RoundedRectangle(cornerRadius: 6, style: .continuous))

                Group {
                    if isSecure && !showPassword {
                        SecureField("", text: $text, prompt: placeholder)
                    } else {
                        TextField("", text: $text, prompt: placeholder)
                    }
                }
                .keyboardType(keyboardType)
                .textContentType(textContentType)
                .textInputAutocapitalization(.never)
                .autocorrectionDisabled()
                .foregroundStyle(AppTheme.text)
                .focused($isFocused)

                if isSecure {
                    Button {
                        showPassword.toggle()
                    } label: {
                        Image(systemName: showPassword ? "eye.slash" : "eye")
                            .font(.system(size: 16, weight: .medium))
                            .foregroundStyle(AppTheme.secondaryText)
                            .frame(width: 34, height: 34)
                    }
                    .buttonStyle(.plain)
                    .accessibilityLabel(showPassword ? "Ocultar contraseña" : "Mostrar contraseña")
                }
            }
            .frame(minHeight: 50)
            .padding(.horizontal, 14)
            .background(AppTheme.fieldBackground)
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 12, style: .continuous)
                    .stroke(isFocused ? AppTheme.accent : AppTheme.border, lineWidth: isFocused ? 1.6 : 1)
            )
        }
    }

    private var placeholder: Text {
        Text(title).foregroundColor(AppTheme.placeholder)
    }
}

struct PrimaryButton: View {
    let title: String
    var systemImage: String? = nil
    var isLoading: Bool = false
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 10) {
                if isLoading {
                    ProgressView()
                        .progressViewStyle(CircularProgressViewStyle(tint: .white))
                } else {
                    if let systemImage {
                        Image(systemName: systemImage)
                            .font(.system(size: 16, weight: .bold))
                    }
                    Text(title)
                        .font(.system(size: 16, weight: .bold))
                }
            }
            .foregroundStyle(.white)
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(isLoading ? AnyShapeStyle(AppTheme.primary.opacity(0.72)) : AnyShapeStyle(AppTheme.primaryGradient))
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .shadow(color: AppTheme.accent.opacity(isLoading ? 0 : 0.26), radius: 14, x: 0, y: 8)
        }
        .disabled(isLoading)
        .buttonStyle(.plain)
    }
}

struct SecondaryButton: View {
    let title: String
    let systemImage: String
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            HStack(spacing: 12) {
                Image(systemName: systemImage)
                    .font(.system(size: 16, weight: .bold))
                    .foregroundStyle(AppTheme.primary)
                    .frame(width: 30, height: 30)
                    .background(AppTheme.accentSoft)
                    .clipShape(RoundedRectangle(cornerRadius: 8, style: .continuous))

                Text(title)
                    .font(.system(size: 15, weight: .bold))
                    .foregroundStyle(AppTheme.text)
            }
            .frame(maxWidth: .infinity)
            .frame(height: 54)
            .background(Color.white)
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .stroke(AppTheme.border, lineWidth: 1)
            )
        }
        .buttonStyle(.plain)
    }
}

struct TextLinkButton: View {
    let title: String
    let action: () -> Void

    var body: some View {
        Button(title, action: action)
            .font(.system(size: 14, weight: .bold))
            .foregroundStyle(AppTheme.accent)
    }
}

struct OrDivider: View {
    var body: some View {
        HStack(spacing: 12) {
            Rectangle().fill(AppTheme.border).frame(height: 1)
            Text("o continúa con")
                .font(.system(size: 12, weight: .semibold))
                .foregroundStyle(AppTheme.secondaryText)
                .fixedSize()
            Rectangle().fill(AppTheme.border).frame(height: 1)
        }
    }
}

struct ErrorBanner: View {
    let message: String

    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 15, weight: .semibold))
            Text(message)
                .font(.system(size: 13, weight: .medium))
                .fixedSize(horizontal: false, vertical: true)
            Spacer(minLength: 0)
        }
        .foregroundStyle(AppTheme.danger)
        .padding(12)
        .background(AppTheme.dangerBackground)
        .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        .overlay(
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .stroke(AppTheme.danger.opacity(0.18), lineWidth: 1)
        )
    }
}

struct StatusRow: View {
    let title: String
    let subtitle: String
    let systemImage: String
    var tint: Color = AppTheme.accent

    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            Image(systemName: systemImage)
                .font(.system(size: 17, weight: .semibold))
                .foregroundStyle(tint)
                .frame(width: 34, height: 34)
                .background(tint.opacity(0.12))
                .clipShape(RoundedRectangle(cornerRadius: 10, style: .continuous))

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.system(size: 14, weight: .bold))
                    .foregroundStyle(AppTheme.text)
                Text(subtitle)
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(AppTheme.secondaryText)
                    .fixedSize(horizontal: false, vertical: true)
            }

            Spacer(minLength: 0)
        }
    }
}
