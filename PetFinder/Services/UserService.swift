//
//  UserService.swift
//  PetFinder
//
//  Created by Bruno Gabriel Ferreira Santos on 20/01/2026.
//

import Foundation
import FirebaseFirestore

final class UserService {
    static let shared = UserService()
    private init() {}

    private var db: Firestore { Firestore.firestore() }

    private func userDoc(_ userId: String) -> DocumentReference {
        db.collection("users").document(userId)
    }

    func fetchFavorites(for userId: String) async throws -> [String] {
        let snapshot = try await userDoc(userId).getDocument()
        if snapshot.exists {
            let data = snapshot.data() ?? [:]
            return data["favoritePetIDs"] as? [String] ?? []
        } else {
            try await userDoc(userId).setData([:], merge: true)
            return []
        }
    }

    func addFavorite(petId: String, for userId: String) async throws {
        try await userDoc(userId).setData([
            "favoritePetIDs": FieldValue.arrayUnion([petId])
        ], merge: true)
    }

    func removeFavorite(petId: String, for userId: String) async throws {
        try await userDoc(userId).setData([
            "favoritePetIDs": FieldValue.arrayRemove([petId])
        ], merge: true)
    }
}
