//
//  GoogleSignInManager.swift
//  BiometricLogin
//
//  Created by Erick on 15/07/26.
//

import Combine
import GoogleSignIn
import SwiftUI

class GoogleSignInManager: ObservableObject {
    @Published var isSignedIn = false
    @Published var isSigningIn = false
    @Published var userName: String = ""
    @Published var userEmail: String = ""
    @Published var errorMessage: String?

    func signIn() {
        guard let rootViewController = getRootViewController()?.topMostViewController else {
            errorMessage = "No se pudo abrir el inicio de sesión con Google"
            return
        }

        isSigningIn = true

        GIDSignIn.sharedInstance.signIn(withPresenting: rootViewController) { result, error in
            DispatchQueue.main.async {
                self.isSigningIn = false

                if let error {
                    let nsError = error as NSError
                    self.errorMessage = "Google Sign-In falló: \(nsError.localizedDescription)"
                    return
                }

                guard let user = result?.user else {
                    self.errorMessage = "Google no devolvió un usuario válido"
                    return
                }

                self.userName = user.profile?.name ?? ""
                self.userEmail = user.profile?.email ?? ""
                self.isSignedIn = true
            }
        }
    }

    func signOut() {
        GIDSignIn.sharedInstance.signOut()
        isSignedIn = false
        userName = ""
        userEmail = ""
    }

    private func getRootViewController() -> UIViewController? {
        UIApplication.shared.connectedScenes
            .filter { $0.activationState == .foregroundActive }
            .compactMap { $0 as? UIWindowScene }
            .compactMap { $0.keyWindow }
            .first?.rootViewController
    }
}

private extension UIViewController {
    var topMostViewController: UIViewController {
        if let presentedViewController {
            return presentedViewController.topMostViewController
        }

        if let navigationController = self as? UINavigationController,
           let visibleViewController = navigationController.visibleViewController {
            return visibleViewController.topMostViewController
        }

        if let tabBarController = self as? UITabBarController,
           let selectedViewController = tabBarController.selectedViewController {
            return selectedViewController.topMostViewController
        }

        return self
    }
}
