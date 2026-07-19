//
//  AuthManager.swift
//  BiometricLogin
//
//  Created by Erick on 16/07/26.
//

//
//  AuthManager.swift
//  BiometricLogin
//
//  ObservableObject central: expone el estado de sesión a toda la app
//  y centraliza la lógica de Firebase Auth (email/password, Google,
//  Apple) + Firestore (perfil) + Face ID (reautenticación local).
//

import Foundation
import FirebaseAuth
import FirebaseFirestore
import GoogleSignIn
import UIKit
import AuthenticationServices

@MainActor
final class AuthManager: ObservableObject {

    static let shared = AuthManager()

    @Published var isAuthenticated: Bool = false
    @Published var currentUser: FirebaseAuth.User?
    @Published var userProfile: UserProfile?

    @Published var isLoading: Bool = false
    @Published var errorMessage: String?

    private let db = Firestore.firestore()
    private var authHandle: AuthStateDidChangeListenerHandle?
    private let appleCoordinator = AppleSignInCoordinator()

    private init() {
        // Escucha cambios de sesión de Firebase en tiempo real
        authHandle = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            guard let self else { return }
            self.currentUser = user
            self.isAuthenticated = user != nil
            if let user {
                Task { await self.fetchProfile(uid: user.uid) }
            } else {
                self.userProfile = nil
            }
        }
    }

    deinit {
        if let authHandle {
            Auth.auth().removeStateDidChangeListener(authHandle)
        }
    }

    // MARK: - Helpers de error

    private func setError(_ message: String) {
        self.errorMessage = message
        self.isLoading = false
    }

    // MARK: - Registro con Email y Password

    func register(nombre: String, apellido: String, email: String, password: String) async {
        errorMessage = nil
        isLoading = true

        do {
            let result = try await Auth.auth().createUser(withEmail: email, password: password)

            // Actualiza el displayName en Firebase Auth
            let changeRequest = result.user.createProfileChangeRequest()
            changeRequest.displayName = "\(nombre) \(apellido)"
            try await changeRequest.commitChanges()

            // Guarda el perfil extendido en Firestore
            let profile = UserProfile(
                id: result.user.uid,
                nombre: nombre,
                apellido: apellido,
                email: email,
                creadoEn: Date()
            )
            try await db.collection("usuarios").document(result.user.uid).setData(profile.dictionary)

            self.userProfile = profile
            self.isLoading = false
        } catch {
            setError(mapFirebaseError(error))
        }
    }

    // MARK: - Login con Email y Password

    func signIn(email: String, password: String) async {
        errorMessage = nil
        isLoading = true
        do {
            try await Auth.auth().signIn(withEmail: email, password: password)
            self.isLoading = false
        } catch {
            setError(mapFirebaseError(error))
        }
    }

    // MARK: - Login con Google

    func signInWithGoogle() async {
        errorMessage = nil
        isLoading = true

        guard let rootVC = topViewController() else {
            setError("No se pudo iniciar el flujo de Google")
            return
        }

        do {
            let result = try await GIDSignIn.sharedInstance.signIn(withPresenting: rootVC)
            guard let idToken = result.user.idToken?.tokenString else {
                setError("No se pudo obtener el token de Google")
                return
            }
            let accessToken = result.user.accessToken.tokenString

            let credential = GoogleAuthProvider.credential(withIDToken: idToken, accessToken: accessToken)
            let authResult = try await Auth.auth().signIn(with: credential)

            // Si es la primera vez que inicia sesión, crea su perfil en Firestore
            await createProfileIfNeeded(
                uid: authResult.user.uid,
                nombre: result.user.profile?.givenName ?? "Usuario",
                apellido: result.user.profile?.familyName ?? "",
                email: authResult.user.email ?? ""
            )

            self.isLoading = false
        } catch {
            setError(mapFirebaseError(error))
        }
    }

    // MARK: - Login con Apple

    func signInWithApple() {
        errorMessage = nil
        isLoading = true

        appleCoordinator.startSignInWithAppleFlow { [weak self] result in
            guard let self else { return }
            Task { @MainActor in
                switch result {
                case .success(let data):
                    let credential = OAuthProvider.credential(
                        providerID: AuthProviderID.apple,
                        idToken: data.idToken,
                        rawNonce: data.nonce
                    )
                    do {
                        let authResult = try await Auth.auth().signIn(with: credential)

                        let nombre = data.fullName?.givenName ?? "Usuario"
                        let apellido = data.fullName?.familyName ?? ""

                        await self.createProfileIfNeeded(
                            uid: authResult.user.uid,
                            nombre: nombre,
                            apellido: apellido,
                            email: authResult.user.email ?? ""
                        )
                        self.isLoading = false
                    } catch {
                        self.setError(self.mapFirebaseError(error))
                    }
                case .failure(let error):
                    // El usuario canceló el flujo: no mostramos error molesto
                    if (error as NSError).code != ASAuthorizationError.canceled.rawValue {
                        self.setError("No se pudo iniciar sesión con Apple")
                    } else {
                        self.isLoading = false
                    }
                }
            }
        }
    }

    // MARK: - Face ID

    var isFaceIDLoginEnabled: Bool {
        KeychainManager.shared.isFaceIDEnabled
    }

    var faceIDSavedEmail: String? {
        KeychainManager.shared.savedAccountEmail
    }

    /// Se llama después de un login/registro exitoso con email+password
    /// para asociar la cuenta actual a Face ID (como cuando "enrolas" tu huella en Yape).
    func enableFaceIDLogin(email: String, password: String) {
        KeychainManager.shared.saveCredentials(email: email, password: password)
    }

    func disableFaceIDLogin() {
        KeychainManager.shared.deleteCredentials()
    }

    func signInWithFaceID() async {
        errorMessage = nil

        guard let creds = KeychainManager.shared.getCredentials() else {
            setError("No hay una cuenta asociada a Face ID. Inicia sesión y actívalo primero.")
            return
        }

        BiometricManager.shared.authenticate(reason: "Inicia sesión en tu cuenta") { [weak self] result in
            guard let self else { return }
            Task { @MainActor in
                switch result {
                case .success:
                    await self.signIn(email: creds.email, password: creds.password)
                case .failure:
                    self.setError("No se pudo validar tu identidad")
                }
            }
        }
    }

    // MARK: - Logout

    func signOut() {
        do {
            try Auth.auth().signOut()
            GIDSignIn.sharedInstance.signOut()
        } catch {
            errorMessage = "No se pudo cerrar sesión"
        }
    }

    // MARK: - Firestore helpers

    private func fetchProfile(uid: String) async {
        do {
            let snapshot = try await db.collection("usuarios").document(uid).getDocument()
            guard let data = snapshot.data() else { return }

            self.userProfile = UserProfile(
                id: uid,
                nombre: data["nombre"] as? String ?? "",
                apellido: data["apellido"] as? String ?? "",
                email: data["email"] as? String ?? "",
                creadoEn: (data["creadoEn"] as? Timestamp)?.dateValue() ?? Date()
            )
        } catch {
            print("Error obteniendo perfil: \(error.localizedDescription)")
        }
    }

    private func createProfileIfNeeded(uid: String, nombre: String, apellido: String, email: String) async {
        let docRef = db.collection("usuarios").document(uid)
        do {
            let snapshot = try await docRef.getDocument()
            if !snapshot.exists {
                let profile = UserProfile(id: uid, nombre: nombre, apellido: apellido, email: email, creadoEn: Date())
                try await docRef.setData(profile.dictionary)
                self.userProfile = profile
            } else {
                await fetchProfile(uid: uid)
            }
        } catch {
            print("Error creando perfil: \(error.localizedDescription)")
        }
    }

    // MARK: - Utilidades

    private func topViewController() -> UIViewController? {
        guard let windowScene = UIApplication.shared.connectedScenes.first as? UIWindowScene,
              let root = windowScene.windows.first?.rootViewController else {
            return nil
        }
        var top = root
        while let presented = top.presentedViewController {
            top = presented
        }
        return top
    }

    private func mapFirebaseError(_ error: Error) -> String {
        let code = AuthErrorCode(rawValue: (error as NSError).code)
        switch code {
        case .emailAlreadyInUse: return "Este correo ya está registrado"
        case .invalidEmail: return "El correo no es válido"
        case .weakPassword: return "La contraseña es muy débil (mínimo 6 caracteres)"
        case .wrongPassword, .invalidCredential: return "Correo o contraseña incorrectos"
        case .userNotFound: return "No existe una cuenta con ese correo"
        case .networkError: return "Revisa tu conexión a internet"
        default: return error.localizedDescription
        }
    }
}
