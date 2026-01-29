//
//  ProfileView.swift
//  PetFinder
//
//  Created by Bruno Gabriel Ferreira Santos on 19/01/2026.
//

import SwiftUI

struct ProfileView: View {
    @EnvironmentObject private var authVM: AuthViewModel

    var body: some View {
        NavigationStack {
            VStack(spacing: 24) {
                Spacer(minLength: 16)

                // Avatar
                ZStack {
                    Circle()
                        .fill(Color.blue.opacity(0.2))
                        .frame(width: 100, height: 100)
                    Text(initials())
                        .font(.title)
                        .fontWeight(.bold)
                        .foregroundColor(.blue)
                }

                // Name & Email
                VStack(spacing: 4) {
                    Text(displayName())
                        .font(.title2)
                        .fontWeight(.semibold)
                    Text(authVM.user?.email ?? "")
                        .foregroundColor(.secondary)
                }

                // Actions
                VStack(spacing: 12) {
                    Button(action: signOut) {
                        Text("Terminar sessão")
                            .foregroundColor(.white)
                            .fontWeight(.semibold)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.red)
                            .cornerRadius(12)
                    }
                }
                .padding(.horizontal)

                Spacer()
            }
            .navigationTitle("Perfil")
        }
    }

    private func displayName() -> String {
        if let name = authVM.user?.name, !name.isEmpty { return name }
        let email = authVM.user?.email ?? "Utilizador"
        return email
    }

    private func initials() -> String {
        if let name = authVM.user?.name, !name.isEmpty {
            let parts = name.split(separator: " ")
            let first = parts.first?.prefix(1) ?? "?"
            let last = parts.dropFirst().first?.prefix(1) ?? ""
            return String(first + last)
        }
        if let emailFirst = authVM.user?.email.prefix(1) { return String(emailFirst).uppercased() }
        return "?"
    }

    private func signOut() {
        authVM.signOut()
    }
}
