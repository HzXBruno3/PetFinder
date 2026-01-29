//
//  AuthService.swift
//  PetFinder
//
//  Created by Bruno Gabriel Ferreira Santos on 19/01/2026.
//

import Foundation
import FirebaseAuth

final class AuthService {
    static let shared = AuthService()
    private init() {}

    func signIn(email: String, password: String) async throws {
        _ = try await Auth.auth().signIn(withEmail: email, password: password)
    }

    func signUp(name: String?, email: String, password: String) async throws {
        let result = try await Auth.auth().createUser(withEmail: email, password: password)
        if let name, !name.isEmpty {
            let change = result.user.createProfileChangeRequest()
            change.displayName = name
            try await change.commitChanges()
        }
    }

    func signOut() throws {
        try Auth.auth().signOut()
    }

    var currentUser: FirebaseAuth.User? {
        Auth.auth().currentUser
    }
}
