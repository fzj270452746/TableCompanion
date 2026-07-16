//
//  MTCTileView.swift
//  MahjongTableCompanion
//
//  A UIView that draws a single mahjong tile via MTCTileRenderer.
//

import UIKit

final class MTCTileView: UIView {

    var tile: MTCTile {
        didSet { setNeedsDisplay() }
    }

    init(tile: MTCTile = .back) {
        self.tile = tile
        super.init(frame: .zero)
        backgroundColor = .clear
        isOpaque = false
        contentMode = .redraw
    }

    required init?(coder: NSCoder) {
        self.tile = .back
        super.init(coder: coder)
        backgroundColor = .clear
        isOpaque = false
        contentMode = .redraw
    }

    override func draw(_ rect: CGRect) {
        guard let ctx = UIGraphicsGetCurrentContext() else { return }
        MTCTileRenderer.draw(tile, in: bounds, context: ctx)
    }

    /// Convenience: build a horizontal stack of tiles at a fixed tile width.
    static func makeRow(_ tiles: [MTCTile], tileWidth: CGFloat, spacing: CGFloat = 6) -> UIStackView {
        let stack = UIStackView()
        stack.axis = .horizontal
        stack.spacing = spacing
        stack.alignment = .center
        stack.distribution = .fillEqually
        let height = MTCTileRenderer.height(forWidth: tileWidth)
        for t in tiles {
            let v = MTCTileView(tile: t)
            v.translatesAutoresizingMaskIntoConstraints = false
            v.widthAnchor.constraint(equalToConstant: tileWidth).isActive = true
            v.heightAnchor.constraint(equalToConstant: height).isActive = true
            stack.addArrangedSubview(v)
        }
        return stack
    }
}
