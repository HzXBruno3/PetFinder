//
//  ContentView.swift
//  PetFinder
//
//  Created by Bruno Gabriel Ferreira Santos on 09/01/2026.
//

import SwiftUI

struct ContentView: View {
    @EnvironmentObject private var authVM: AuthViewModel

    var body: some View {
        Group {
            if authVM.isAuthenticated {
                TabView {
                    HomeView()
                        .tabItem {
                            Label("Home", systemImage: "house")
                        }
                    
                    NearbyPetsView()
                        .tabItem {
                            Label("Perto de Si", systemImage: "location")
                        }

                    FavoritesView()
                        .tabItem {
                            Label("Favorites", systemImage: "heart")
                        }

                    SettingsView()
                        .tabItem {
                            Label("Definições", systemImage: "gear")
                        }

                    ProfileView()
                        .tabItem {
                            Label("Perfil", systemImage: "person")
                        }
                }
            } else {
                LoginView()
            }
        }
    }
}


#Preview {
    ContentView()
        .environmentObject(AuthViewModel())
}
