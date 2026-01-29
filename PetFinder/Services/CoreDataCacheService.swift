//
//  CoreDataCacheService.swift
//  PetFinder
//
//  Created by Bruno Gabriel Ferreira Santos on 20/01/2026.
//

import Foundation
import CoreData

final class CoreDataCacheService {
    static let shared = CoreDataCacheService()
    private init() {}

    private var ttlSeconds: TimeInterval {
        let seconds = UserDefaults.standard.integer(forKey: "cache_ttl_seconds")
        return seconds > 0 ? TimeInterval(seconds) : 3600 // default 1h
    }

    func loadPets() throws -> [Pet]? {
        let ctx = CoreDataStack.shared.mainContext
        let req = NSFetchRequest<NSManagedObject>(entityName: "PetEntity")
        let now = Date()
        let ttlDate = Date(timeIntervalSince1970: now.timeIntervalSince1970 - ttlSeconds)
        let pred = NSPredicate(format: "savedAt >= %@", ttlDate as NSDate)
        req.predicate = pred

        let objs = try ctx.fetch(req)
        guard !objs.isEmpty else { return nil }
        return objs.compactMap { Self.toPet(managed: $0) }
    }

    func savePets(_ pets: [Pet]) throws {
        let ctx = CoreDataStack.shared.backgroundContext
        try ctx.performAndWait {
            // clear existing
            let delReq = NSFetchRequest<NSFetchRequestResult>(entityName: "PetEntity")
            let batch = NSBatchDeleteRequest(fetchRequest: delReq)
            try ctx.execute(batch)

            // insert
            for pet in pets {
                let entity = NSEntityDescription.entity(forEntityName: "PetEntity", in: ctx)!
                let obj = NSManagedObject(entity: entity, insertInto: ctx)
                Self.fill(managed: obj, from: pet)
                obj.setValue(Date(), forKey: "savedAt")
            }
            if ctx.hasChanges { try ctx.save() }
        }
    }

    func clearPets() throws {
        let ctx = CoreDataStack.shared.backgroundContext
        try ctx.performAndWait {
            let delReq = NSFetchRequest<NSFetchRequestResult>(entityName: "PetEntity")
            let batch = NSBatchDeleteRequest(fetchRequest: delReq)
            try ctx.execute(batch)
            if ctx.hasChanges { try ctx.save() }
        }
    }

    private static func fill(managed: NSManagedObject, from pet: Pet) {
        managed.setValue(pet.id, forKey: "id")
        managed.setValue(pet.petName, forKey: "petName")
        managed.setValue(pet.primaryBreed, forKey: "primaryBreed")
        managed.setValue(pet.age, forKey: "age")
        managed.setValue(pet.sex, forKey: "sex")
        managed.setValue(pet.size, forKey: "size")
        managed.setValue(pet.addrCity, forKey: "addrCity")
        managed.setValue(pet.addrStateCode, forKey: "addrStateCode")
        managed.setValue(pet.resultsPhotoURL, forKey: "resultsPhotoURL")
        managed.setValue(pet.largeResultsPhotoURL, forKey: "largeResultsPhotoURL")
        managed.setValue(pet.detailsURL, forKey: "detailsURL")
    }

    private static func toPet(managed: NSManagedObject) -> Pet? {
        guard let id = managed.value(forKey: "id") as? String,
              let petName = managed.value(forKey: "petName") as? String,
              let primaryBreed = managed.value(forKey: "primaryBreed") as? String,
              let age = managed.value(forKey: "age") as? String,
              let sex = managed.value(forKey: "sex") as? String,
              let size = managed.value(forKey: "size") as? String,
              let addrCity = managed.value(forKey: "addrCity") as? String,
              let addrStateCode = managed.value(forKey: "addrStateCode") as? String,
              let resultsPhotoURL = managed.value(forKey: "resultsPhotoURL") as? String,
              let largeResultsPhotoURL = managed.value(forKey: "largeResultsPhotoURL") as? String,
              let detailsURL = managed.value(forKey: "detailsURL") as? String else {
            return nil
        }

        // Provide default values for fields that are not cached
        return Pet(
            petID: id,
            petName: petName,
            sex: sex,
            age: age,
            size: size,
            order: 0,
            primaryPhotoID: 0,
            primaryBreedID: 0,
            primaryBreed: primaryBreed,
            secondaryBreed: nil,
            addrCity: addrCity,
            addrStateCode: addrStateCode,
            detailsURL: detailsURL,
            resultsPhotoURL: resultsPhotoURL,
            resultsPhotoWidth: 0,
            resultsPhotoHeight: 0,
            largeResultsPhotoURL: largeResultsPhotoURL,
            largeResultsPhotoWidth: 0,
            largeResultsPhotoHeight: 0
        )
    }
}
