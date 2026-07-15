import SwiftUI
import AuthenticationServices

struct ContentView: View {
    @State private var username = ""
    @State private var password = ""
    @State private var isLoggedIn = false
    @State private var showAlert = false
    @State private var alertMessage = ""
    
    private let biometricManager = BiometricAuthManager()
    @StateObject private var appleManager = AppleSignInManager()
    @StateObject private var googleManager = GoogleSignInManager()
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 16) {
                
                Text("Iniciar Sesión")
                    .font(.largeTitle)
                    .bold()
                
                TextField("Usuario", text: $username)
                    .textFieldStyle(.roundedBorder)
                
                SecureField("Contraseña", text: $password)
                    .textFieldStyle(.roundedBorder)
                
                // Login tradicional
                Button(action: loginTraditional) {
                    Text("Ingresar")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(10)
                }
                
                Divider().padding(.vertical, 8)
                
                // Face ID
                Button(action: loginWithFaceID) {
                    HStack {
                        Image(systemName: "faceid")
                        Text("Ingresar con Face ID")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.black)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                }
                
                // Sign in with Apple (botón nativo)
                SignInWithAppleButton(.signIn) { request in
                    request.requestedScopes = [.fullName, .email]
                } onCompletion: { result in
                    switch result {
                    case .success(let authorization):
                        appleManager.handleAuthorization(authorization)
                    case .failure(let error):
                        appleManager.handleError(error)
                    }
                }
                .signInWithAppleButtonStyle(.black)
                .frame(height: 45)
                .cornerRadius(10)
                
                // Sign in with Google
                Button(action: { googleManager.signIn() }) {
                    HStack {
                        Image(systemName: "globe")
                        Text("Ingresar con Google")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.red)
                    .foregroundColor(.white)
                    .cornerRadius(10)
                }
                
            }
            .padding()
            .navigationDestination(isPresented: $isLoggedIn) {
                HomeView()
            }
            .alert(alertMessage, isPresented: $showAlert) {
                Button("OK", role: .cancel) {}
            }
            // Detecta login exitoso desde Apple o Google
            .onChange(of: appleManager.isSignedIn) { _, newValue in
                if newValue { isLoggedIn = true }
            }
            .onChange(of: googleManager.isSignedIn) { _, newValue in
                if newValue { isLoggedIn = true }
            }
            .onAppear {
                appleManager.checkExistingSignIn()
            }
        }
    }
    
    func loginTraditional() {
        if !username.isEmpty && !password.isEmpty {
            isLoggedIn = true
        } else {
            alertMessage = "Ingresa usuario y contraseña"
            showAlert = true
        }
    }
    
    func loginWithFaceID() {
        biometricManager.authenticateWithFaceID { result in
            switch result {
            case .success:
                isLoggedIn = true
            case .failure(let error):
                switch error {
                case .notAvailable:
                    alertMessage = "Face ID no está disponible en este dispositivo"
                case .failed, .userCancelled:
                    alertMessage = "No se pudo autenticar con Face ID"
                }
                showAlert = true
            }
        }
    }
}

#Preview {
    ContentView()
}
