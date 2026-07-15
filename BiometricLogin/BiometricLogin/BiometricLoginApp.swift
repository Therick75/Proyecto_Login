//
//  BiometricLoginApp.swift
//  BiometricLogin
//
//  Created by Erick on 15/07/26.
//

import SwiftUI
import GoogleSignIn

@main
struct BiometricLoginApp: App {
    
    init() {
        GIDSignIn.sharedInstance.configuration = GIDConfiguration(
            clientID: "481779549011-clpun61fkhunjge41gbqn7fri2v3skqo.apps.googleusercontent.com"
        )
    }
    
    var body: some Scene {
        WindowGroup {
            ContentView()
                .onOpenURL { url in
                    GIDSignIn.sharedInstance.handle(url)
                }
        }
    }
}
