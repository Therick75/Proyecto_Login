//
//  UserProfile.swift
//  BiometricLogin
//
//  Created by Erick on 16/07/26.
//

//
//  UserProfile.swift
//  BiometricLogin
//

import Foundation

struct UserProfile: Codable, Identifiable {
    var id: String            // uid de Firebase Auth
    var nombre: String
    var apellido: String
    var email: String
    var creadoEn: Date

    var nombreCompleto: String {
        "\(nombre) \(apellido)"
    }

    var dictionary: [String: Any] {
        [
            "nombre": nombre,
            "apellido": apellido,
            "email": email,
            "creadoEn": creadoEn
        ]
    }
}
