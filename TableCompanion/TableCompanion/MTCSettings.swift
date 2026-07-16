//
//  MTCSettings.swift
//  MahjongTableCompanion
//
//  UserDefaults-backed app settings and live "current session" state that
//  doesn't warrant Core Data persistence (round tracker, tile wall notes).
//

import Foundation

final class MTCSettings {

    static let shared = MTCSettings()
    private let defaults = UserDefaults.standard
    private init() {}

    private enum Key {
        static let hasSeeded = "mtc.hasSeeded"
        static let roundWind = "mtc.round.wind"       // 0=E,1=S,2=W,3=N
        static let roundNumber = "mtc.round.number"   // 1...4
        static let honba = "mtc.round.honba"
        static let dealerSeat = "mtc.round.dealer"
        static let includeWest = "mtc.round.includeWest"
        static let tileWallNotes = "mtc.tilewall.notes"
        static let doraIndicator = "mtc.tilewall.dora"
        static let startPosition = "mtc.tilewall.start"
        static let wallRemaining = "mtc.tilewall.remaining"
        static let lastTableName = "mtc.session.lastTable"
    }

    var hasSeeded: Bool {
        get { defaults.bool(forKey: Key.hasSeeded) }
        set { defaults.set(newValue, forKey: Key.hasSeeded) }
    }

    // MARK: Round tracker

    var roundWind: Int {
        get { defaults.integer(forKey: Key.roundWind) }
        set { defaults.set(newValue, forKey: Key.roundWind) }
    }

    var roundNumber: Int {
        get { max(1, defaults.integer(forKey: Key.roundNumber)) }
        set { defaults.set(newValue, forKey: Key.roundNumber) }
    }

    var honba: Int {
        get { defaults.integer(forKey: Key.honba) }
        set { defaults.set(newValue, forKey: Key.honba) }
    }

    var dealerSeat: Int {
        get { defaults.integer(forKey: Key.dealerSeat) }
        set { defaults.set(newValue, forKey: Key.dealerSeat) }
    }

    var includeWestRound: Bool {
        get { defaults.bool(forKey: Key.includeWest) }
        set { defaults.set(newValue, forKey: Key.includeWest) }
    }

    // MARK: Tile wall

    var tileWallNotes: String {
        get { defaults.string(forKey: Key.tileWallNotes) ?? "" }
        set { defaults.set(newValue, forKey: Key.tileWallNotes) }
    }

    var doraIndicator: Int {
        // -1 == not set
        get { defaults.object(forKey: Key.doraIndicator) == nil ? -1 : defaults.integer(forKey: Key.doraIndicator) }
        set { defaults.set(newValue, forKey: Key.doraIndicator) }
    }

    var startPosition: Int {
        get { defaults.integer(forKey: Key.startPosition) }
        set { defaults.set(newValue, forKey: Key.startPosition) }
    }

    var wallRemaining: Int {
        get {
            if defaults.object(forKey: Key.wallRemaining) == nil { return 70 }
            return defaults.integer(forKey: Key.wallRemaining)
        }
        set { defaults.set(newValue, forKey: Key.wallRemaining) }
    }

    var lastTableName: String? {
        get { defaults.string(forKey: Key.lastTableName) }
        set { defaults.set(newValue, forKey: Key.lastTableName) }
    }
}
