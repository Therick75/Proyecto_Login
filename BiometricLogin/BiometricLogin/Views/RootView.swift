//
//  RootView.swift
//  BiometricLogin
//
//  Created by Erick on 16/07/26.
//
//
//  RootView.swift
//  BiometricLogin
//

import SwiftUI

struct RootView: View {
    @EnvironmentObject var authManager: AuthManager

    var body: some View {
        Group {
            if authManager.isAuthenticated {
                HomeView()
            } else {
                LoginView()
            }
        }
        .animation(.easeInOut, value: authManager.isAuthenticated)
    }
}

#Preview {
    RootView().environmentObject(AuthManager.shared)
}
