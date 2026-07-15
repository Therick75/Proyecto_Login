import LocalAuthentication
import Foundation

class BiometricAuthManager {
    
    enum BiometricError: Error {
        case notAvailable
        case failed
        case userCancelled
    }
    
    func authenticateWithFaceID(completion: @escaping (Result<Bool, BiometricError>) -> Void) {
        let context = LAContext()
        var error: NSError?
        
        // Verifica si el dispositivo soporta autenticación biométrica
        guard context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: &error) else {
            completion(.failure(.notAvailable))
            return
        }
        
        let reason = "Inicia sesión usando Face ID"
        
        context.evaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, localizedReason: reason) { success, authError in
            DispatchQueue.main.async {
                if success {
                    completion(.success(true))
                } else {
                    completion(.failure(.failed))
                }
            }
        }
    }
    
    // Detecta si el dispositivo tiene Face ID (no Touch ID)
    func biometricType() -> LABiometryType {
        let context = LAContext()
        _ = context.canEvaluatePolicy(.deviceOwnerAuthenticationWithBiometrics, error: nil)
        return context.biometryType
    }
}
