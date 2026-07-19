//
//  BiometricManager.swift
//  BiometricLogin
//
//  Created by Erick on 16/07/26.
//

//
//  BiometricManager.swift
//  BiometricLogin
//
//  Maneja la evaluación de Face ID / Touch ID con LocalAuthentication.
//

import Foundation
import LocalAuthentication

enum BiometricType {
    case none
    case touchID
    case faceID
}

final class BiometricManager {

    static let shared = BiometricManager()
    private init() {}

    /// Tipo de biometría disponible en el dispositivo
    var biometricType: BiometricType {
        let context = LAContext()
        var error: NSError?

        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            return .none
        }

        switch context.biometryType {
        case .faceID: return .faceID
        case .touchID: return .touchID
        default: return .none
        }
    }

    /// Evalúa Face ID / Touch ID y devuelve el resultado por closure
    func authenticate(reason: String = "Inicia sesión con Face ID",
                       completion: @escaping (Result<Void, Error>) -> Void) {
        let context = LAContext()
        context.localizedCancelTitle = "Usar contraseña"
        var error: NSError?

        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            completion(.failure(error ?? NSError(domain: "Biometric", code: -1)))
            return
        }

        context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason) { success, evalError in
            DispatchQueue.main.async {
                if success {
                    completion(.success(()))
                } else {
                    completion(.failure(evalError ?? NSError(domain: "Biometric", code: -2)))
                }
            }
        }
    }
}
