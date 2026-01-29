//
//  HomeView.swift
//  PetFinder
//
//  Created by Bruno Gabriel Ferreira Santos on 19/01/2026.
//

import SwiftUI

struct HomeView: View {

    @StateObject private var viewModel = HomeViewModel()
    @EnvironmentObject private var authVM: AuthViewModel

    // MARK: - Filtros
    @State private var selectedSpecies: String? = nil // Dog | Cat | nil
    @State private var selectedGender: String? = nil  // Male | Female | nil

    var body: some View {
        NavigationStack {
            VStack(alignment: .leading, spacing: 16) {

                // MARK: - Botões de Filtro
                HStack(spacing: 12) {

                    FilterButton(
                        systemImage: "dog.fill",
                        isSelected: selectedSpecies == "Dog"
                    ) {
                        selectedSpecies = selectedSpecies == "Dog" ? nil : "Dog"
                    }

                    FilterButton(
                        systemImage: "cat.fill",
                        isSelected: selectedSpecies == "Cat"
                    ) {
                        selectedSpecies = selectedSpecies == "Cat" ? nil : "Cat"
                    }

                    FilterButton(
                        systemImage: "m.circle.fill",
                        isSelected: selectedGender == "Male"
                    ) {
                        selectedGender = selectedGender == "Male" ? nil : "Male"
                    }

                    FilterButton(
                        systemImage: "f.circle.fill",
                        isSelected: selectedGender == "Female"
                    ) {
                        selectedGender = selectedGender == "Female" ? nil : "Female"
                    }
                }
                .padding(.horizontal)


                // MARK: - Lista de Pets
                ScrollView {
                    VStack(spacing: 16) {

                        if viewModel.isLoading {
                            ProgressView("Loading...")
                                .padding()
                        }

                        if let error = viewModel.errorMessage {
                            Text(error)
                                .foregroundColor(.red)
                                .padding()
                        }

                        ForEach(viewModel.pets.filter { pet in

                            // Deriva espécie a partir da raça
                            let petSpecies: String
                            if pet.primaryBreed.lowercased().contains("cat") ||
                               pet.primaryBreed.lowercased().contains("coon") ||
                               pet.primaryBreed.lowercased().contains("gato") {
                                petSpecies = "Cat"
                            } else {
                                petSpecies = "Dog"
                            }

                            let speciesMatch = selectedSpecies == nil || petSpecies == selectedSpecies
                            let genderMatch = selectedGender == nil || pet.sex == selectedGender

                            return speciesMatch && genderMatch

                        }) { pet in

                            HStack(alignment: .top, spacing: 12) {
                                NavigationLink(destination: DetailsView(pet: pet)) {
                                    HStack(alignment: .top, spacing: 12) {
                                        AsyncImage(url: URL(string: pet.resultsPhotoURL)) { image in
                                            image
                                                .resizable()
                                                .scaledToFill()
                                        } placeholder: {
                                            ProgressView()
                                        }
                                        .frame(width: 100, height: 100)
                                        .clipped()
                                        .cornerRadius(12)

                                        VStack(alignment: .leading, spacing: 4) {
                                            Text(pet.petName)
                                                .font(.headline)
                                                .foregroundColor(.black)

                                            Text("\(pet.primaryBreed) • \(pet.age)")
                                                .font(.subheadline)
                                                .foregroundColor(.secondary)

                                            Text("\(pet.addrCity), \(pet.addrStateCode)")
                                                .font(.caption)
                                                .foregroundColor(.gray)
                                        }
                                    }
                                }

                                Spacer()

                                Button(action: {
                                    Task { await authVM.toggleFavorite(petId: pet.id) }
                                }) {
                                    Image(systemName: authVM.isFavorite(pet.id) ? "heart.fill" : "heart")
                                        .font(.title3)
                                        .foregroundColor(authVM.isFavorite(pet.id) ? .red : .gray)
                                }
                                .buttonStyle(.plain)
                            }
                            .padding()
                            .cornerRadius(12)
                        }

                        Spacer().frame(height: 80)
                    }
                    .padding()
                }
            }
            .navigationTitle("Pets")
            .foregroundStyle(.blue)
            .task {
                await viewModel.loadPets()
            }
        }
    }
}

#Preview {
    HomeView()
        .environmentObject(AuthViewModel())
}

struct FilterButton: View {

    let systemImage: String
    let isSelected: Bool
    let action: () -> Void

    var body: some View {
        Button(action: action) {
            Image(systemName: systemImage)
                .font(.system(size: 30, weight: .semibold))
                .foregroundColor(isSelected ? .white : .blue)
                .frame(maxWidth: .infinity, minHeight: 60)
                .background(
                    isSelected ? Color.blue : Color(.white)
                )
                .cornerRadius(12)
        }
    }
}



