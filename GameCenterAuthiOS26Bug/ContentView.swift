import SwiftUI
import GameKit

struct ContentView: View {
    
    var body: some View {
        NavigationView {
            ZStack {
                Color("BackgroundColor").edgesIgnoringSafeArea(.all)
                VStack(alignment: .center, spacing: 32) {
                    NavigationLink(destination: AuthenticationView()) {
                        Text("Authentication")
                    }
                    .buttonStyle(PrimaryButtonStyle())
                    .buttonStyle(PrimaryButtonStyle())
                    .buttonStyle(PrimaryButtonStyle())
                }
            }
            .navigationTitle(Text("GameKit"))
        }
    }
}

struct ContentView_Previews: PreviewProvider {
    static var previews: some View {
        ContentView()
    }
}

struct PrimaryButtonStyle: ButtonStyle {
    func makeBody(configuration: Self.Configuration) -> some View {
        configuration.label
            .font(.title)
            .padding(32)
            .foregroundColor(configuration.isPressed ? Color("ButtonColor") : Color("ButtonTextColor"))
            .background(configuration.isPressed ? Color("ButtonTextColor") : Color("ButtonColor"))
            .cornerRadius(32)
    }
}

