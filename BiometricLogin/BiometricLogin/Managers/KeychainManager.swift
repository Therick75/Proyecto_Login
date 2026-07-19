//
//  KeychainManager.swift
//  BiometricLogin
//
//  Created by Erick on 16/07/26.
//

//
//  KeychainManager.swift
//  BiometricLogin
//
//  Guarda de forma segura el email y password del usuario para poder
//  reautenticar con Firebase después de validar Face ID / Touch ID.
//  Nunca se guardan en UserDefaults, solo en el Keychain del sistema.
//

import Foundation
import Security

final class KeychainManager {

    static let shared = KeychainManager()
    private init() {}

    private let service = "com.tuapp.biometriclogin"

    // MARK: - Guardar credenciales

    @discardableResult
    func saveCredentials(email: String, password: String) -> Bool {
        // Primero eliminamos cualquier credencial previa
        deleteCredentials()

        let account = email
        guard let passwordData = password.data(using: .utf8) else { return false }

        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: account,
            kSecValueData as String: passwordData,
            kSecAttrAccessible as String: kSecAttrAccessibleWhenUnlockedThisDeviceOnly
        ]

        // Guardamos también qué cuenta es la "activa" para Face ID
        UserDefaults.standard.set(email, forKey: "faceid_account_email")
        UserDefaults.standard.set(true, forKey: "faceid_enabled")

        let status = SecItemAdd(query as CFDictionary, nil)
        return status == errSecSuccess
    }

    // MARK: - Leer credenciales

    func getCredentials() -> (email: String, password: String)? {
        guard let email = UserDefaults.standard.string(forKey: "faceid_account_email") else {
            return nil
        }

        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: email,
            kSecReturnData as String: true,
            kSecMatchLimit as String: kSecMatchLimitOne
        ]

        var item: CFTypeRef?
        let status = SecItemCopyMatching(query as CFDictionary, &item)

        guard status == errSecSuccess,
              let data = item as? Data,
              let password = String(data: data, encoding: .utf8) else {
            return nil
        }

        return (email, password)
    }

    // MARK: - Borrar credenciales (logout / deshabilitar Face ID)

    @discardableResult
    func deleteCredentials() -> Bool {
        guard let email = UserDefaults.standard.string(forKey: "faceid_account_email") else {
            return true
        }

        let query: [String: Any] = [
            kSecClass as String: kSecClassGenericPassword,
            kSecAttrService as String: service,
            kSecAttrAccount as String: email
        ]

        let status = SecItemDelete(query as CFDictionary)

        UserDefaults.standard.removeObject(forKey: "faceid_account_email")
        UserDefaults.standard.set(false, forKey: "faceid_enabled")

        return status == errSecSuccess || status == errSecItemNotFound
    }

    var isFaceIDEnabled: Bool {
        UserDefaults.standard.bool(forKey: "faceid_enabled")
    }

    var savedAccountEmail: String? {
        UserDefaults.standard.string(forKey: "faceid_account_email")
    }
}
