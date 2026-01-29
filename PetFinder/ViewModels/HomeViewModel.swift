//
//  HomeViewModel.swift
//  PetFinder
//
//  Created by Bruno Gabriel Ferreira Santos on 19/01/2026.
//

import Combine
import Foundation

@MainActor
final class HomeViewModel: ObservableObject {

    @Published var pets: [Pet] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    func loadPets() async {
        isLoading = true
        errorMessage = nil

        do {
            pets = try await PetService.shared.fetchPets()
        } catch {
            errorMessage = error.localizedDescription
        }

        isLoading = false
    }
}
