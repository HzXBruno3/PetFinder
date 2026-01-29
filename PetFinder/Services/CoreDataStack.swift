//
//  CoreDataStack.swift
//  PetFinder
//
//  Created by Bruno Gabriel Ferreira Santos on 20/01/2026.
//

import Foundation
import CoreData

final class CoreDataStack {
    static let shared = CoreDataStack()

    let persistentStoreCoordinator: NSPersistentStoreCoordinator
    let mainContext: NSManagedObjectContext
    let backgroundContext: NSManagedObjectContext

    private init() {
        let model = Self.makeModel()
        persistentStoreCoordinator = NSPersistentStoreCoordinator(managedObjectModel: model)

        let fm = FileManager.default
        let storeURL = fm.urls(for: .cachesDirectory, in: .userDomainMask).first!
            .appendingPathComponent("petfinder_cache.sqlite")

        do {
            try persistentStoreCoordinator.addPersistentStore(ofType: NSSQLiteStoreType,
                                                              configurationName: nil,
                                                              at: storeURL,
                                                              options: [NSMigratePersistentStoresAutomaticallyOption: true,
                                                                       NSInferMappingModelAutomaticallyOption: true])
        } catch {
            fatalError("Failed to add Core Data store: \(error)")
        }

        mainContext = NSManagedObjectContext(concurrencyType: .mainQueueConcurrencyType)
        mainContext.persistentStoreCoordinator = persistentStoreCoordinator

        backgroundContext = NSManagedObjectContext(concurrencyType: .privateQueueConcurrencyType)
        backgroundContext.persistentStoreCoordinator = persistentStoreCoordinator
    }

    static func makeModel() -> NSManagedObjectModel {
        let model = NSManagedObjectModel()

        // PetEntity
        let petEntity = NSEntityDescription()
        petEntity.name = "PetEntity"
        petEntity.managedObjectClassName = NSStringFromClass(NSManagedObject.self)

        var properties: [NSAttributeDescription] = []

        func attr(_ name: String, _ type: NSAttributeType) -> NSAttributeDescription {
            let a = NSAttributeDescription()
            a.name = name
            a.attributeType = type
            a.isOptional = true
            return a
        }

        properties.append(contentsOf: [
            attr("id", .stringAttributeType),
            attr("petName", .stringAttributeType),
            attr("primaryBreed", .stringAttributeType),
            attr("age", .stringAttributeType),
            attr("sex", .stringAttributeType),
            attr("size", .stringAttributeType),
            attr("addrCity", .stringAttributeType),
            attr("addrStateCode", .stringAttributeType),
            attr("resultsPhotoURL", .stringAttributeType),
            attr("largeResultsPhotoURL", .stringAttributeType),
            attr("detailsURL", .stringAttributeType),
            attr("savedAt", .dateAttributeType)
        ])

        petEntity.properties = properties
        model.entities = [petEntity]
        return model
    }
}
