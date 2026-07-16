//
//  MTCDataService.swift
//  MahjongTableCompanion
//
//  Service layer over the Core Data stack. View controllers talk to this
//  instead of touching NSManagedObjectContext directly (MVC + Service Layer).
//

import Foundation
import CoreData
import UIKit

// MARK: - Lightweight value snapshots (decoupled from Core Data types)

struct MTCPlayer {
    var id: UUID
    var name: String
    var colorIndex: Int
    var preferredSeat: Int      // -1 = none
    var lastPlayed: Date?
    var favorite: Bool
}

struct MTCTableSetup {
    var id: UUID
    var name: String
    var clothColorIndex: Int
    var seatOrientation: Int
    var windArrangement: Int
    var dicePosition: Int
    var accessoryNotes: String?
    var updatedAt: Date
}

struct MTCNote {
    var id: UUID
    var text: String
    var category: Int          // 0=rule,1=agreement,2=match
    var pinned: Bool
    var createdAt: Date
}

struct MTCSession {
    var id: UUID
    var date: Date
    var location: String?
    var playerNames: String?
    var ruleSet: String?
    var notes: String?
    var tableName: String?
}

// MARK: - Service

final class MTCDataService {

    static let shared = MTCDataService()

    private var context: NSManagedObjectContext {
        (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
    }

    private init() {}

    private func save() {
        (UIApplication.shared.delegate as? AppDelegate)?.saveContext()
    }

    // MARK: Players

    func fetchPlayers() -> [MTCPlayer] {
        let request = NSFetchRequest<MTCPlayerMO>(entityName: "MTCPlayerMO")
        request.sortDescriptors = [
            NSSortDescriptor(key: "favorite", ascending: false),
            NSSortDescriptor(key: "name", ascending: true)
        ]
        let result = (try? context.fetch(request)) ?? []
        return result.map(map(player:))
    }

    func favoritePlayers() -> [MTCPlayer] {
        fetchPlayers().filter { $0.favorite }
    }

    @discardableResult
    func createPlayer(name: String, colorIndex: Int, preferredSeat: Int) -> MTCPlayer {
        let mo = MTCPlayerMO(context: context)
        mo.id = UUID()
        mo.name = name
        mo.colorIndex = Int16(colorIndex)
        mo.preferredSeat = Int16(preferredSeat)
        mo.favorite = false
        mo.createdAt = Date()
        save()
        return map(player: mo)
    }
    
    func sortPlayesr() {
        let request = NSFetchRequest<MTCPlayerMO>(entityName: "MTCPlayerMO")
        request.sortDescriptors = [
            NSSortDescriptor(key: "favorite", ascending: false),
            NSSortDescriptor(key: "name", ascending: true)
        ]
        
        suaygte()
    }

    func updatePlayer(_ player: MTCPlayer) {
        guard let mo = playerMO(player.id) else { return }
        mo.name = player.name
        mo.colorIndex = Int16(player.colorIndex)
        mo.preferredSeat = Int16(player.preferredSeat)
        mo.favorite = player.favorite
        mo.lastPlayed = player.lastPlayed
        save()
    }

    func toggleFavorite(_ id: UUID) {
        guard let mo = playerMO(id) else { return }
        mo.favorite.toggle()
        save()
    }

    func markPlayed(_ ids: [UUID]) {
        let now = Date()
        for id in ids { playerMO(id)?.lastPlayed = now }
        save()
    }

    func deletePlayer(_ id: UUID) {
        guard let mo = playerMO(id) else { return }
        context.delete(mo)
        save()
    }

    private func playerMO(_ id: UUID) -> MTCPlayerMO? {
        let request = NSFetchRequest<MTCPlayerMO>(entityName: "MTCPlayerMO")
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        request.fetchLimit = 1
        return try? context.fetch(request).first
    }

    private func map(player mo: MTCPlayerMO) -> MTCPlayer {
        MTCPlayer(id: mo.id, name: mo.name, colorIndex: Int(mo.colorIndex),
                  preferredSeat: Int(mo.preferredSeat), lastPlayed: mo.lastPlayed,
                  favorite: mo.favorite)
    }

    // MARK: Tables

    func fetchTables() -> [MTCTableSetup] {
        let request = NSFetchRequest<MTCTableMO>(entityName: "MTCTableMO")
        request.sortDescriptors = [NSSortDescriptor(key: "updatedAt", ascending: false)]
        let result = (try? context.fetch(request)) ?? []
        return result.map(map(table:))
    }

    @discardableResult
    func createTable(_ table: MTCTableSetup) -> MTCTableSetup {
        let mo = MTCTableMO(context: context)
        mo.id = table.id
        mo.createdAt = Date()
        apply(table, to: mo)
        save()
        return map(table: mo)
    }

    func updateTable(_ table: MTCTableSetup) {
        guard let mo = tableMO(table.id) else { return }
        apply(table, to: mo)
        save()
    }

    func deleteTable(_ id: UUID) {
        guard let mo = tableMO(id) else { return }
        context.delete(mo)
        save()
    }

    private func apply(_ table: MTCTableSetup, to mo: MTCTableMO) {
        mo.name = table.name
        mo.clothColorIndex = Int16(table.clothColorIndex)
        mo.seatOrientation = Int16(table.seatOrientation)
        mo.windArrangement = Int16(table.windArrangement)
        mo.dicePosition = Int16(table.dicePosition)
        mo.accessoryNotes = table.accessoryNotes
        mo.updatedAt = Date()
    }

    private func tableMO(_ id: UUID) -> MTCTableMO? {
        let request = NSFetchRequest<MTCTableMO>(entityName: "MTCTableMO")
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        request.fetchLimit = 1
        return try? context.fetch(request).first
    }

    private func map(table mo: MTCTableMO) -> MTCTableSetup {
        MTCTableSetup(id: mo.id, name: mo.name, clothColorIndex: Int(mo.clothColorIndex),
                      seatOrientation: Int(mo.seatOrientation),
                      windArrangement: Int(mo.windArrangement),
                      dicePosition: Int(mo.dicePosition),
                      accessoryNotes: mo.accessoryNotes, updatedAt: mo.updatedAt)
    }

    // MARK: Notes

    func fetchNotes() -> [MTCNote] {
        let request = NSFetchRequest<MTCNoteMO>(entityName: "MTCNoteMO")
        request.sortDescriptors = [
            NSSortDescriptor(key: "pinned", ascending: false),
            NSSortDescriptor(key: "createdAt", ascending: false)
        ]
        let result = (try? context.fetch(request)) ?? []
        return result.map(map(note:))
    }

    func pinnedNotes() -> [MTCNote] { fetchNotes().filter { $0.pinned } }

    @discardableResult
    func createNote(text: String, category: Int) -> MTCNote {
        let mo = MTCNoteMO(context: context)
        mo.id = UUID()
        mo.text = text
        mo.category = Int16(category)
        mo.pinned = false
        mo.createdAt = Date()
        save()
        return map(note: mo)
    }

    func togglePin(_ id: UUID) {
        guard let mo = noteMO(id) else { return }
        mo.pinned.toggle()
        save()
    }

    func deleteNote(_ id: UUID) {
        guard let mo = noteMO(id) else { return }
        context.delete(mo)
        save()
    }

    private func noteMO(_ id: UUID) -> MTCNoteMO? {
        let request = NSFetchRequest<MTCNoteMO>(entityName: "MTCNoteMO")
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        request.fetchLimit = 1
        return try? context.fetch(request).first
    }

    private func map(note mo: MTCNoteMO) -> MTCNote {
        MTCNote(id: mo.id, text: mo.text, category: Int(mo.category),
                pinned: mo.pinned, createdAt: mo.createdAt)
    }

    // MARK: Sessions

    func fetchSessions(search: String? = nil) -> [MTCSession] {
        let request = NSFetchRequest<MTCSessionMO>(entityName: "MTCSessionMO")
        request.sortDescriptors = [NSSortDescriptor(key: "date", ascending: false)]
        if let q = search, !q.trimmingCharacters(in: .whitespaces).isEmpty {
            request.predicate = NSPredicate(
                format: "location CONTAINS[cd] %@ OR playerNames CONTAINS[cd] %@ OR ruleSet CONTAINS[cd] %@ OR tableName CONTAINS[cd] %@",
                q, q, q, q)
        }
        let result = (try? context.fetch(request)) ?? []
        return result.map(map(session:))
    }

    @discardableResult
    func createSession(_ s: MTCSession) -> MTCSession {
        let mo = MTCSessionMO(context: context)
        mo.id = s.id
        mo.date = s.date
        mo.location = s.location
        mo.playerNames = s.playerNames
        mo.ruleSet = s.ruleSet
        mo.notes = s.notes
        mo.tableName = s.tableName
        save()
        return map(session: mo)
    }

    func deleteSession(_ id: UUID) {
        let request = NSFetchRequest<MTCSessionMO>(entityName: "MTCSessionMO")
        request.predicate = NSPredicate(format: "id == %@", id as CVarArg)
        if let mo = try? context.fetch(request).first {
            context.delete(mo)
            save()
        }
    }

    private func map(session mo: MTCSessionMO) -> MTCSession {
        MTCSession(id: mo.id, date: mo.date, location: mo.location,
                   playerNames: mo.playerNames, ruleSet: mo.ruleSet,
                   notes: mo.notes, tableName: mo.tableName)
    }

    // MARK: Seeding

    /// Populates a little demo content on first launch so the dashboard is
    /// never empty. Controlled by MTCSettings.hasSeeded.
    func seedIfNeeded() {
        guard !MTCSettings.shared.hasSeeded else { return }
        MTCSettings.shared.hasSeeded = true

        createPlayer(name: "Akira", colorIndex: 0, preferredSeat: 0)
        createPlayer(name: "Mei", colorIndex: 1, preferredSeat: 1)
        createPlayer(name: "Kenji", colorIndex: 2, preferredSeat: 2)
        createPlayer(name: "Yuki", colorIndex: 3, preferredSeat: 3)

        var t = MTCTableSetup(id: UUID(), name: "Living Room Classic",
                              clothColorIndex: 0, seatOrientation: 0,
                              windArrangement: 0, dicePosition: 0,
                              accessoryNotes: "Two dice, wooden rack set.",
                              updatedAt: Date())
        createTable(t)
        t = MTCTableSetup(id: UUID(), name: "Tournament Teal",
                          clothColorIndex: 2, seatOrientation: 1,
                          windArrangement: 0, dicePosition: 1,
                          accessoryNotes: "Auto-shuffle table.", updatedAt: Date())
        createTable(t)

        createNote(text: "Riichi requires 1000-point stick on the table.", category: 0)
        createNote(text: "No swapping seats after East 2.", category: 1)
    }
}
