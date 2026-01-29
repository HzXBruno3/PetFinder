//
//  Pet.swift
//  PetFinder
//
//  Created by Bruno Gabriel Ferreira Santos on 19/01/2026.
//

import Foundation

struct PetsResponse: Codable {
    let status: String
    let pets: [Pet]
}

// MARK: - Pet
struct Pet: Codable, Identifiable {
    let petID, petName, sex, age: String
    let size: String
    let order, primaryPhotoID, primaryBreedID: Int
    let primaryBreed: String
    let secondaryBreed: String?
    let addrCity, addrStateCode: String
    let detailsURL, resultsPhotoURL: String
    let resultsPhotoWidth, resultsPhotoHeight: Int
    let largeResultsPhotoURL: String
    let largeResultsPhotoWidth, largeResultsPhotoHeight: Int
    
    var id: String { petID }

    enum CodingKeys: String, CodingKey {
        case petID = "pet_id"
        case petName = "pet_name"
        case sex, age, size, order
        case primaryPhotoID = "primaryPhotoId"
        case primaryBreedID = "primary_breed_id"
        case primaryBreed = "primary_breed"
        case secondaryBreed = "secondary_breed"
        case addrCity = "addr_city"
        case addrStateCode = "addr_state_code"
        case detailsURL = "details_url"
        case resultsPhotoURL = "results_photo_url"
        case resultsPhotoWidth = "results_photo_width"
        case resultsPhotoHeight = "results_photo_height"
        case largeResultsPhotoURL = "large_results_photo_url"
        case largeResultsPhotoWidth = "large_results_photo_width"
        case largeResultsPhotoHeight = "large_results_photo_height"
    }
}

