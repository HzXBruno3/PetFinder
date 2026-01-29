//
//  NearbyPetsView.swift
//  PetFinder
//
//  Created by Bruno Gabriel Ferreira Santos on 22/01/2026.
//

import SwiftUI

struct NearbyPetsView: View {
    @StateObject private var viewModel = NearbyPetsViewModel()
    
    var body: some View {
        NavigationStack {
            ZStack(alignment: .topTrailing) {
                VStack {
                    if viewModel.isLoading {
                        ProgressView("A procurar pets perto de si...")
                    } else if let error = viewModel.errorMessage {
                        Text(error).foregroundColor(.red)
                    } else if viewModel.pets.isEmpty {
                        Text("Não foram encontrados pets perto de si.")
                    } else {
                        List(viewModel.pets) { pet in
                            HStack {
                                AsyncImage(url: URL(string: pet.resultsPhotoURL)) { image in
                                    image.resizable()
                                } placeholder: {
                                    Color.gray
                                }
                                .frame(width: 60, height: 60)
                                .clipShape(RoundedRectangle(cornerRadius: 8))
                                VStack(alignment: .leading) {
                                    Text(pet.petName).font(.headline)
                                    Text(pet.primaryBreed).font(.subheadline).foregroundColor(.secondary)
                                    Text(pet.addrCity).font(.caption).foregroundColor(.secondary)
                                }
                            }
                        }
                        .listStyle(.plain)
                    }
                }
                if let city = viewModel.userCity, !city.isEmpty {
                    Text("📍 " + city)
                        .font(.caption)
                        .padding(8)
                        .background(Color(.systemGray6))
                        .cornerRadius(10)
                        .padding([.top, .trailing], 12)
                }
            }
            .navigationTitle("Pets Perto de Si")
            .onAppear { viewModel.loadNearbyPets() }
        }
    }
}

#Preview {
    NearbyPetsView()
}
