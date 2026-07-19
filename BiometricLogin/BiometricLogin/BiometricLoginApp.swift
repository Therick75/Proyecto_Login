//
//  BiometricLoginApp.swift
//  BiometricLogin
//
//  Created by Erick on 16/07/26.
//

//
//  BiometricLoginApp.swift
//  BiometricLogin
//
//  NOTA: si ya tienes tu propio archivo @main con FirebaseApp.configure(),
//  no dupliques este archivo — solo copia el AppDelegate y el .onOpenURL
//  a tu proyecto existente.
//

import SwiftUI
import FirebaseCore
import GoogleSignIn

class AppDelegate: NSObject, UIApplicationDelegate {
    func application(_ application: UIApplication,
                      didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]? = nil) -> Bool {
        FirebaseApp.configure()
        return true
    }
}

@main
struct BiometricLoginApp: App {
    @UIApplicationDelegateAdaptor(AppDelegate.self) var appDelegate
    @StateObject private var authManager = AuthManager.shared

    var body: some Scene {
        WindowGroup {
            RootView()
                .environmentObject(authManager)
                .onOpenURL { url in
                    // Requerido para que Google Sign-In complete el flujo OAuth
                    GIDSignIn.sharedInstance.handle(url)
                }
        }
    }
}
