//
//  MTCCoreDataStack.swift
//  MahjongTableCompanion
//
//  Programmatic Core Data stack. The managed object model is defined in code
//  (rather than the .xcdatamodeld) so the entities stay in lockstep with the
//  NSManagedObject subclasses below and the build never depends on the
//  model-compiler output.
//

import Foundation
import CoreData

// MARK: - Managed object subclasses

@objc(MTCPlayerMO)
final class MTCPlayerMO: NSManagedObject {
    @NSManaged var id: UUID
    @NSManaged var name: String
    @NSManaged var colorIndex: Int16
    @NSManaged var preferredSeat: Int16      // 0=E,1=S,2=W,3=N, -1=none
    @NSManaged var lastPlayed: Date?
    @NSManaged var favorite: Bool
    @NSManaged var createdAt: Date
}

@objc(MTCTableMO)
final class MTCTableMO: NSManagedObject {
    @NSManaged var id: UUID
    @NSManaged var name: String
    @NSManaged var clothColorIndex: Int16
    @NSManaged var seatOrientation: Int16    // 0=E-bottom,1=S-bottom,...
    @NSManaged var windArrangement: Int16    // 0=standard,1=reversed
    @NSManaged var dicePosition: Int16       // 0=center,1=dealer,2=custom
    @NSManaged var accessoryNotes: String?
    @NSManaged var createdAt: Date
    @NSManaged var updatedAt: Date
}

@objc(MTCNoteMO)
final class MTCNoteMO: NSManagedObject {
    @NSManaged var id: UUID
    @NSManaged var text: String
    @NSManaged var category: Int16           // 0=rule,1=agreement,2=match
    @NSManaged var pinned: Bool
    @NSManaged var createdAt: Date
}

@objc(MTCSessionMO)
final class MTCSessionMO: NSManagedObject {
    @NSManaged var id: UUID
    @NSManaged var date: Date
    @NSManaged var location: String?
    @NSManaged var playerNames: String?      // comma-separated snapshot
    @NSManaged var ruleSet: String?
    @NSManaged var notes: String?
    @NSManaged var tableName: String?
}

// MARK: - Stack

final class MTCCoreDataStack {

    static let shared = MTCCoreDataStack()

    private init() {}

    /// Builds the model in code.
    static func makeModel() -> NSManagedObjectModel {
        let model = NSManagedObjectModel()

        let player = entity(name: "MTCPlayerMO", class: MTCPlayerMO.self, attributes: [
            attr("id", .UUIDAttributeType),
            attr("name", .stringAttributeType),
            attr("colorIndex", .integer16AttributeType),
            attr("preferredSeat", .integer16AttributeType),
            attr("lastPlayed", .dateAttributeType, optional: true),
            attr("favorite", .booleanAttributeType),
            attr("createdAt", .dateAttributeType)
        ])

        let table = entity(name: "MTCTableMO", class: MTCTableMO.self, attributes: [
            attr("id", .UUIDAttributeType),
            attr("name", .stringAttributeType),
            attr("clothColorIndex", .integer16AttributeType),
            attr("seatOrientation", .integer16AttributeType),
            attr("windArrangement", .integer16AttributeType),
            attr("dicePosition", .integer16AttributeType),
            attr("accessoryNotes", .stringAttributeType, optional: true),
            attr("createdAt", .dateAttributeType),
            attr("updatedAt", .dateAttributeType)
        ])

        let note = entity(name: "MTCNoteMO", class: MTCNoteMO.self, attributes: [
            attr("id", .UUIDAttributeType),
            attr("text", .stringAttributeType),
            attr("category", .integer16AttributeType),
            attr("pinned", .booleanAttributeType),
            attr("createdAt", .dateAttributeType)
        ])

        let session = entity(name: "MTCSessionMO", class: MTCSessionMO.self, attributes: [
            attr("id", .UUIDAttributeType),
            attr("date", .dateAttributeType),
            attr("location", .stringAttributeType, optional: true),
            attr("playerNames", .stringAttributeType, optional: true),
            attr("ruleSet", .stringAttributeType, optional: true),
            attr("notes", .stringAttributeType, optional: true),
            attr("tableName", .stringAttributeType, optional: true)
        ])

        model.entities = [player, table, note, session]
        return model
    }

    private static func entity(name: String,
                               class cls: NSManagedObject.Type,
                               attributes: [NSAttributeDescription]) -> NSEntityDescription {
        let e = NSEntityDescription()
        e.name = name
        e.managedObjectClassName = NSStringFromClass(cls)
        e.properties = attributes
        return e
    }

    private static func attr(_ name: String,
                             _ type: NSAttributeType,
                             optional: Bool = false) -> NSAttributeDescription {
        let a = NSAttributeDescription()
        a.name = name
        a.attributeType = type
        a.isOptional = optional
        return a
    }
}
