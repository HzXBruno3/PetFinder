//
//  PetService.swift
//  PetFinder
//
//  Created by Bruno Gabriel Ferreira Santos on 19/01/2026.
//

import Foundation
import CoreData

final class PetService {

    static let shared = PetService()

    private init() {}

    func fetchPets(forceRefresh: Bool = false) async throws -> [Pet] {
        if !forceRefresh {
            do {
                if let cached = try CoreDataCacheService.shared.loadPets() {
                    return cached
                }
            } catch {
                // Ignore cache read errors and continue to network fetch
            }
        }

        let url = URL(string: "https://carlos-aldeias-estg.github.io/pdm2-2025-mock-api/api/pets.json")!

        let (data, response) = try await URLSession.shared.data(from: url)

        guard let httpResponse = response as? HTTPURLResponse,
              200..<300 ~= httpResponse.statusCode else {
            throw URLError(.badServerResponse)
        }

        let decodedResponse = try JSONDecoder().decode(PetsResponse.self, from: data)
        try? CoreDataCacheService.shared.savePets(decodedResponse.pets)
        return decodedResponse.pets
    }
}
