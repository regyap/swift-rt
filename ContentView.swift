import SwiftUI

struct ContentView: View {
    @State private var showFriends = false
    @State private var showSettings = false

    var body: some View {
        NavigationStack {
            ZStack {
                // Background gradient
                LinearGradient(
                    colors: [Color.blue, Color.purple],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                VStack(spacing: 20) {
                    Text("SwiftRT")
                        .font(.largeTitle)
                        .fontWeight(.bold)

                    Text("High-performance runtime in Swift")
                        .font(.subheadline)
                        .foregroundColor(.white.opacity(0.8))

                    Button(action: {
                        print("Get Started tapped")
                    }) {
                        Text("Get Started")
                            .padding()
                            .frame(maxWidth: 200)
                            .background(Color.white)
                            .foregroundColor(.black)
                            .cornerRadius(10)
                    }

                    Button(action: {
                        showFriends = true
                    }) {
                        Text("Friends")
                            .padding()
                            .frame(maxWidth: 200)
                            .background(Color.white.opacity(0.2))
                            .foregroundColor(.white)
                            .cornerRadius(10)
                    }

                    Button(action: {
                        showSettings = true
                    }) {
                        Text("Settings")
                            .padding()
                            .frame(maxWidth: 200)
                            .background(Color.white.opacity(0.2))
                            .foregroundColor(.white)
                            .cornerRadius(10)
                    }
                }
                .padding()
            }
            .navigationDestination(isPresented: $showFriends) {
                FriendsView()
            }
            .navigationDestination(isPresented: $showSettings) {
                SettingsView()
            }
        }
    }
}

#Preview {
    ContentView()
}