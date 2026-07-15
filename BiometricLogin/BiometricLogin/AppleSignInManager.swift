//
//  AppleSignInManager.swift
//  BiometricLogin
//
//  Created by Erick on 15/07/26.
//

import AuthenticationServices
import Combine
import SwiftUI

class AppleSignInManager: NSObject, ObservableObject {
    @Published var isSignedIn = false
    @Published var userName: String = ""
    @Published var userEmail: String = ""
    @Published var errorMessage: String?

    func handleAuthorization(_ authorization: ASAuthorization) {
        if let credential = authorization.credential as? ASAuthorizationAppleIDCredential {
            let userID = credential.user
            let fullName = credential.fullName
            let email = credential.email

            // Guarda el userID para futuras sesiones
            UserDefaults.standard.set(userID, forKey: "appleUserID")

            DispatchQueue.main.async {
                if let name = fullName {
                    self.userName = "\(name.givenName ?? "") \(name.familyName ?? "")"
                }
                if let email = email {
                    self.userEmail = email
                }
                self.isSignedIn = true
            }
        }
    }

    func handleError(_ error: Error) {
        DispatchQueue.main.async {
            self.errorMessage = error.localizedDescription
        }
    }

    // Verifica si el usuario ya había iniciado sesión antes
    func checkExistingSignIn() {
        guard let userID = UserDefaults.standard.string(forKey: "appleUserID") else { return }
        let provider = ASAuthorizationAppleIDProvider()
        provider.getCredentialState(forUserID: userID) { state, _ in
            DispatchQueue.main.async {
                if state == .authorized {
                    self.isSignedIn = true
                }
            }
        }
    }
}
