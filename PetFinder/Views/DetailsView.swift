//
//  DetailsView.swift
//  PetFinder
//
//  Created by Bruno Gabriel Ferreira Santos on 19/01/2026.
//

import SwiftUI

struct DetailsView: View {
    let pet: Pet
    @EnvironmentObject private var authVM: AuthViewModel

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {

                // Foto grande
                AsyncImage(url: URL(string: pet.largeResultsPhotoURL)) { image in
                    image
                        .resizable()
                        .scaledToFill()
                        .frame(maxWidth: .infinity, maxHeight: 300)
                        .clipped()
                } placeholder: {
                    ProgressView()
                        .frame(maxWidth: .infinity, maxHeight: 300)
                }

                // Informações principais
                VStack(alignment: .leading, spacing: 8) {
                    Text(pet.petName)
                        .font(.title)
                        .bold()

                    Text("\(pet.primaryBreed) • \(pet.age) • \(pet.sex)")
                        .font(.subheadline)
                        .foregroundColor(.secondary)

                    Text("Tamanho: \(pet.size)")
                        .font(.subheadline)

                    Text("Localização: \(pet.addrCity), \(pet.addrStateCode)")
                        .font(.subheadline)

                    if let secondary = pet.secondaryBreed, !secondary.isEmpty {
                        Text("Raça secundária: \(secondary)")
                            .font(.subheadline)
                    }

                    // Botão Favoritos
                    Button(action: {
                        Task { await authVM.toggleFavorite(petId: pet.id) }
                    }) {
                        HStack {
                            Image(systemName: authVM.isFavorite(pet.id) ? "heart.fill" : "heart")
                                .foregroundColor(authVM.isFavorite(pet.id) ? .red : .blue)
                            Text(authVM.isFavorite(pet.id) ? "Remover dos Favoritos" : "Adicionar aos Favoritos")
                                .fontWeight(.semibold)
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color(.systemGray6))
                        .cornerRadius(12)
                    }
                }
                .padding(.horizontal)
            }
        }
        .navigationTitle(pet.petName)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                if let shareURL = shareURL() {
                    ShareLink(item: shareURL,
                              subject: Text("Conhece o \(pet.petName)!"),
                              message: Text("\(pet.petName) • \(pet.primaryBreed), em \(pet.addrCity), \(pet.addrStateCode)")) {
                        Image(systemName: "square.and.arrow.up")
                    }
                    .accessibilityLabel("Partilhar")
                } else {
                    Image(systemName: "square.and.arrow.up")
                        .foregroundColor(.gray)
                        .opacity(0.5)
                }
            }
        }
    }

    private func shareURL() -> URL? {
        if let url = URL(string: pet.detailsURL) { return url }
        if let url = URL(string: pet.resultsPhotoURL) { return url }
        if let url = URL(string: pet.largeResultsPhotoURL) { return url }
        return nil
    }
}
