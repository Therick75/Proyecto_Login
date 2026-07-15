import SwiftUI

struct HomeView: View {
    var body: some View {
        VStack {
            Image(systemName: "checkmark.circle.fill")
                .font(.system(size: 60))
                .foregroundColor(.green)
            Text("¡Bienvenido!")
                .font(.title)
                .padding(.top)
        }
        .navigationTitle("Inicio")
    }
}
