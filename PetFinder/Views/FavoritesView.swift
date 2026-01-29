//
//  FavoritesView.swift
//  PetFinder
//
//  Created by Bruno Gabriel Ferreira Santos on 19/01/2026.
//

import SwiftUI

struct FavoritesView: View {
    @EnvironmentObject private var authVM: AuthViewModel
    @State private var pets: [Pet] = []
    @State private var isLoading = false
    @State private var errorMessage: String?

    var favoriteIds: [String] { authVM.user?.favoritePetIDs ?? [] }

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {
                if isLoading {
                    ProgressView("A carregar favoritos...")
                        .padding()
                }

                if let error = errorMessage {
                    Text(error)
                        .foregroundColor(.red)
                        .padding()
                }

                let favoritePets = pets.filter { favoriteIds.contains($0.id) }

                if favoritePets.isEmpty && !isLoading {
                    Text("Não tem favoritos ainda.")
                        .foregroundColor(.secondary)
                        .padding()
                }

                ScrollView {
                    VStack(spacing: 12) {
                        ForEach(favoritePets) { pet in
                            NavigationLink(destination: DetailsView(pet: pet)) {
                                HStack(spacing: 12) {
                                    AsyncImage(url: URL(string: pet.resultsPhotoURL)) { image in
                                        image.resizable().scaledToFill()
                                    } placeholder: { ProgressView() }
                                    .frame(width: 80, height: 80)
                                    .clipped()
                                    .cornerRadius(10)

                                    VStack(alignment: .leading) {
                                        Text(pet.petName).font(.headline)
                                        Text("\(pet.primaryBreed) • \(pet.age)")
                                            .font(.subheadline)
                                            .foregroundColor(.secondary)
                                    }
                                    Spacer()
                                    Image(systemName: "heart.fill")
                                        .foregroundColor(.red)
                                }
                                .padding(.horizontal)
                            }
                        }
                    }
                }
            }
            .navigationTitle("Favoritos")
            .foregroundStyle(.blue)
            .task { await loadPetsIfNeeded() }
        }
    }

    private func loadPetsIfNeeded() async {
        if pets.isEmpty {
            await loadPets()
        }
    }

    private func loadPets() async {
        isLoading = true
        errorMessage = nil
        defer { isLoading = false }
        do {
            pets = try await PetService.shared.fetchPets()
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
