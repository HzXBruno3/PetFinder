//
//  User.swift
//  PetFinder
//
//  Created by Bruno Gabriel Ferreira Santos on 19/01/2026.
//

import Foundation

struct UserModel: Identifiable, Codable {
    var id: String
    var name: String?
    var email: String
    var favoritePetIDs: [String] = []
}
