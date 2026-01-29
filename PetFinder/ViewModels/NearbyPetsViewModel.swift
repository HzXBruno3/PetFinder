//
//  NearbyPetsViewModel.swift
//  PetFinder
//
//  Created by Bruno Gabriel Ferreira Santos on 22/01/2026.
//

import Foundation
import CoreLocation
import Combine

@MainActor
final class NearbyPetsViewModel: ObservableObject {
    @Published var pets: [Pet] = []
    @Published var isLoading = false
    @Published var errorMessage: String?
    @Published var userCity: String? = nil
    
    private let geoService = GeoService.shared
    private let petService = PetService.shared
    
    func loadNearbyPets() {
        isLoading = true
        errorMessage = nil
        Task {
            do {
                guard let userLocation = await geoService.getCurrentLocation() else {
                    errorMessage = "Não foi possível obter a localização."
                    isLoading = false
                    return
                }
                userCity = userLocation.city
                let allPets = try await petService.fetchPets()
                // Exemplo: filtrar pets na mesma cidade (pode ser melhorado para usar coordenadas)
                let nearby = allPets.filter { $0.addrCity.lowercased() == userLocation.city.lowercased() }
                pets = nearby
            } catch {
                errorMessage = error.localizedDescription
            }
            isLoading = false
        }
    }
}
