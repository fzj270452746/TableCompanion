//
//  MTCTile.swift
//  MahjongTableCompanion
//
//  Value model describing a single mahjong tile face.
//

import UIKit

/// The suit / category of a mahjong tile face.
enum MTCTileSuit {
    case dots        // 筒
    case bamboo      // 条
    case characters  // 万
    case wind        // 东南西北
    case dragon      // 中发白
    case flower      // 花
    case back        // tile back (no face)
}

/// A fully described tile face used by `MTCTileRenderer` / `MTCTileView`.
struct MTCTile: Equatable {
    var suit: MTCTileSuit
    /// For number suits: 1...9. For wind: 0=E,1=S,2=W,3=N. For dragon: 0=Red,1=Green,2=White.
    var value: Int

    init(_ suit: MTCTileSuit, _ value: Int = 0) {
        self.suit = suit
        self.value = value
    }

    static let back = MTCTile(.back, 0)

    /// A representative, visually varied set used for decorative rows.
    static var brandRow: [MTCTile] {
        [
            MTCTile(.dragon, 0),
            MTCTile(.bamboo, 1),
            MTCTile(.characters, 5),
            MTCTile(.dots, 8),
            MTCTile(.wind, 0)
        ]
    }

    /// The four seat winds in East-South-West-North order.
    static var winds: [MTCTile] {
        [MTCTile(.wind, 0), MTCTile(.wind, 1), MTCTile(.wind, 2), MTCTile(.wind, 3)]
    }

    /// Short label such as "E", "5m", "8p".
    var shortLabel: String {
        switch suit {
        case .dots:        return "\(value)p"
        case .bamboo:      return "\(value)s"
        case .characters:  return "\(value)m"
        case .wind:        return ["E", "S", "W", "N"][safe: value] ?? "E"
        case .dragon:      return ["Red", "Grn", "Wht"][safe: value] ?? "Red"
        case .flower:      return "F\(value)"
        case .back:        return ""
        }
    }
}

extension Array {
    subscript(safe index: Int) -> Element? {
        indices.contains(index) ? self[index] : nil
    }
}
