//
//  AuthViewModel.swift
//  PetFinder
//
//  Created by Bruno Gabriel Ferreira Santos on 20/01/2026.
//

import Foundation
import Combine
import FirebaseAuth

@MainActor
final class AuthViewModel: ObservableObject {

    @Published var user: UserModel?
    @Published var errorMessage: String?
    @Published var isLoading: Bool = false

    private var authHandle: AuthStateDidChangeListenerHandle?

    init() {
        listenAuthChanges()
    }

    deinit {
        if let authHandle {
            Auth.auth().removeStateDidChangeListener(authHandle)
        }
    }

    var isAuthenticated: Bool { user != nil }

    private func listenAuthChanges() {
        authHandle = Auth.auth().addStateDidChangeListener { [weak self] _, user in
            guard let self = self else { return }
            if let user {
                let email = user.email ?? ""
                let name = user.displayName
                self.user = UserModel(id: user.uid, name: name, email: email)
                Task { await self.refreshFavorites() }
            } else {
                self.user = nil
            }
        }
    }

    func signIn(email: String, password: String) async {
        errorMessage = nil
        isLoading = true
        defer { isLoading = false }
        do {
            try await AuthService.shared.signIn(email: email, password: password)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func signUp(name: String?, email: String, password: String) async {
        errorMessage = nil
        isLoading = true
        defer { isLoading = false }
        do {
            try await AuthService.shared.signUp(name: name, email: email, password: password)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func signOut() {
        do {
            try AuthService.shared.signOut()
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func isFavorite(_ petId: String) -> Bool {
        user?.favoritePetIDs.contains(petId) == true
    }

    func refreshFavorites() async {
        guard let uid = AuthService.shared.currentUser?.uid else { return }
        let key = favoritesKey(for: uid)
        let stored = UserDefaults.standard.stringArray(forKey: key) ?? []
        user?.favoritePetIDs = stored
    }

    func toggleFavorite(petId: String) async {
        guard let uid = AuthService.shared.currentUser?.uid else { return }
        if isFavorite(petId) {
            user?.favoritePetIDs.removeAll { $0 == petId }
        } else {
            user?.favoritePetIDs.append(petId)
        }
        persistFavorites(for: uid)
    }

    private func favoritesKey(for uid: String) -> String { "favorites_\(uid)" }

    private func persistFavorites(for uid: String) {
        let key = favoritesKey(for: uid)
        let favs = user?.favoritePetIDs ?? []
        UserDefaults.standard.set(favs, forKey: key)
    }
}

