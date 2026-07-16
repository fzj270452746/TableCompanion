//
//  MTCTileRenderer.swift
//  MahjongTableCompanion
//
//  Unified Core Graphics renderer for ceramic-looking mahjong tiles.
//  Every tile in the app is drawn here — no image assets. The renderer aims
//  for: double rounded corners, visible thickness, soft highlight, inner/outer
//  shadow, contact shadow and a faint reflection, all at a consistent ratio.
//

import UIKit

enum MTCTileRenderer {

    /// Standard tile aspect ratio (width : height). Mahjong tiles are tall.
    static let aspectRatio: CGFloat = 0.72

    /// Returns a tile height that fits the given width at the standard ratio.
    static func height(forWidth width: CGFloat) -> CGFloat { width / aspectRatio }
    static func width(forHeight height: CGFloat) -> CGFloat { height * aspectRatio }

    /// Draws a full tile (body + face) into the current context, filling `rect`.
    static func draw(_ tile: MTCTile, in rect: CGRect, context ctx: CGContext) {
        ctx.saveGState()

        // Leave room for the contact shadow at the bottom.
        let bodyRect = rect.insetBy(dx: rect.width * 0.04, dy: rect.height * 0.04)
        let corner = bodyRect.width * 0.22
        let thickness = bodyRect.height * 0.06

        drawContactShadow(bodyRect: bodyRect, corner: corner, ctx: ctx)
        drawThickness(bodyRect: bodyRect, corner: corner, thickness: thickness, ctx: ctx)

        // Face rect sits on top of the thickness band.
        let faceRect = CGRect(x: bodyRect.minX,
                              y: bodyRect.minY,
                              width: bodyRect.width,
                              height: bodyRect.height - thickness)
        drawCeramicFace(in: faceRect, corner: corner, ctx: ctx)
        drawFaceContent(tile, in: faceRect, ctx: ctx)
        drawHighlight(in: faceRect, corner: corner, ctx: ctx)

        ctx.restoreGState()
    }

    // MARK: - Body pieces

    private static func drawContactShadow(bodyRect: CGRect, corner: CGFloat, ctx: CGContext) {
        let shadowRect = CGRect(x: bodyRect.minX + bodyRect.width * 0.08,
                                y: bodyRect.maxY - bodyRect.height * 0.02,
                                width: bodyRect.width * 0.84,
                                height: bodyRect.height * 0.10)
        let path = UIBezierPath(roundedRect: shadowRect, cornerRadius: shadowRect.height / 2)
        ctx.saveGState()
        ctx.setShadow(offset: CGSize(width: 0, height: 3),
                      blur: 8,
                      color: UIColor(white: 0, alpha: 0.45).cgColor)
        UIColor(white: 0, alpha: 0.35).setFill()
        path.fill()
        ctx.restoreGState()
    }

    /// The gold-ish side band that reads as tile depth.
    private static func drawThickness(bodyRect: CGRect, corner: CGFloat, thickness: CGFloat, ctx: CGContext) {
        let sideRect = CGRect(x: bodyRect.minX,
                              y: bodyRect.minY,
                              width: bodyRect.width,
                              height: bodyRect.height)
        let path = UIBezierPath(roundedRect: sideRect, cornerRadius: corner)
        ctx.saveGState()
        path.addClip()
        let colors = [
            UIColor(red: 0.90, green: 0.86, blue: 0.78, alpha: 1.0).cgColor,
            UIColor(red: 0.78, green: 0.71, blue: 0.58, alpha: 1.0).cgColor
        ] as CFArray
        if let grad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                 colors: colors, locations: [0, 1]) {
            ctx.drawLinearGradient(grad,
                                   start: CGPoint(x: sideRect.midX, y: sideRect.maxY - thickness * 1.6),
                                   end: CGPoint(x: sideRect.midX, y: sideRect.maxY),
                                   options: [])
        }
        ctx.restoreGState()
    }

    /// The white ceramic top face with a subtle vertical gradient.
    private static func drawCeramicFace(in faceRect: CGRect, corner: CGFloat, ctx: CGContext) {
        let path = UIBezierPath(roundedRect: faceRect, cornerRadius: corner)
        ctx.saveGState()
        ctx.setShadow(offset: CGSize(width: 0, height: 1.5),
                      blur: 3,
                      color: UIColor(white: 0, alpha: 0.25).cgColor)
        path.addClip()
        let colors = [
            UIColor(red: 0.996, green: 0.992, blue: 0.980, alpha: 1.0).cgColor,
            UIColor(red: 0.949, green: 0.937, blue: 0.909, alpha: 1.0).cgColor
        ] as CFArray
        if let grad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                 colors: colors, locations: [0, 1]) {
            ctx.drawLinearGradient(grad,
                                   start: CGPoint(x: faceRect.midX, y: faceRect.minY),
                                   end: CGPoint(x: faceRect.midX, y: faceRect.maxY),
                                   options: [])
        }
        ctx.restoreGState()

        // Inner double-rounded bevel line.
        let innerRect = faceRect.insetBy(dx: faceRect.width * 0.06, dy: faceRect.height * 0.05)
        let innerPath = UIBezierPath(roundedRect: innerRect, cornerRadius: corner * 0.7)
        UIColor(white: 0.0, alpha: 0.06).setStroke()
        innerPath.lineWidth = 1
        innerPath.stroke()
    }

    /// Soft top-left highlight sheen.
    private static func drawHighlight(in faceRect: CGRect, corner: CGFloat, ctx: CGContext) {
        let path = UIBezierPath(roundedRect: faceRect, cornerRadius: corner)
        ctx.saveGState()
        path.addClip()
        let highlight = UIBezierPath(ovalIn: CGRect(x: faceRect.minX - faceRect.width * 0.2,
                                                    y: faceRect.minY - faceRect.height * 0.35,
                                                    width: faceRect.width * 1.1,
                                                    height: faceRect.height * 0.6))
        UIColor(white: 1.0, alpha: 0.35).setFill()
        highlight.fill()
        ctx.restoreGState()
    }

    // MARK: - Face content

    private static func drawFaceContent(_ tile: MTCTile, in faceRect: CGRect, ctx: CGContext) {
        let inset = faceRect.insetBy(dx: faceRect.width * 0.16, dy: faceRect.height * 0.12)
        switch tile.suit {
        case .back:
            drawBack(in: faceRect, ctx: ctx)
        case .dots:
            drawDots(count: tile.value, in: inset, ctx: ctx)
        case .bamboo:
            drawBamboo(count: tile.value, in: inset, ctx: ctx)
        case .characters:
            drawCharacters(value: tile.value, in: inset, ctx: ctx)
        case .wind:
            drawGlyph(["東", "南", "西", "北"][safe: tile.value] ?? "東",
                      color: MTCTheme.tableGreen, in: inset)
        case .dragon:
            drawDragon(value: tile.value, in: inset, ctx: ctx)
        case .flower:
            drawGlyph("花", color: UIColor(red: 0.85, green: 0.35, blue: 0.33, alpha: 1), in: inset)
        }
    }

    private static let dotRed = UIColor(red: 0.80, green: 0.24, blue: 0.20, alpha: 1)
    private static let dotBlue = UIColor(red: 0.15, green: 0.35, blue: 0.62, alpha: 1)
    private static let bambooGreen = UIColor(red: 0.16, green: 0.52, blue: 0.30, alpha: 1)

    private static func drawBack(in faceRect: CGRect, ctx: CGContext) {
        // Bamboo-green domed back.
        let r = faceRect.insetBy(dx: faceRect.width * 0.10, dy: faceRect.height * 0.08)
        let path = UIBezierPath(roundedRect: r, cornerRadius: r.width * 0.2)
        ctx.saveGState()
        path.addClip()
        let colors = [
            MTCTheme.tableGreenLite.cgColor,
            MTCTheme.tableGreenDark.cgColor
        ] as CFArray
        if let grad = CGGradient(colorsSpace: CGColorSpaceCreateDeviceRGB(),
                                 colors: colors, locations: [0, 1]) {
            ctx.drawLinearGradient(grad,
                                   start: CGPoint(x: r.minX, y: r.minY),
                                   end: CGPoint(x: r.maxX, y: r.maxY), options: [])
        }
        ctx.restoreGState()
        MTCTheme.gold.withAlphaComponent(0.5).setStroke()
        path.lineWidth = 1.5
        path.stroke()
    }

    private static func drawDots(count: Int, in rect: CGRect, ctx: CGContext) {
        let n = max(1, min(9, count))
        let positions = gridPositions(for: n)
        let cols = positions.map { $0.x }.max().map { Int($0) + 1 } ?? 1
        let rows = positions.map { $0.y }.max().map { Int($0) + 1 } ?? 1
        let cell = min(rect.width / CGFloat(cols), rect.height / CGFloat(rows))
        let dot = cell * 0.62
        let originX = rect.midX - (CGFloat(cols) * cell) / 2
        let originY = rect.midY - (CGFloat(rows) * cell) / 2
        for (i, p) in positions.enumerated() {
            let cx = originX + (p.x + 0.5) * cell
            let cy = originY + (p.y + 0.5) * cell
            let circleRect = CGRect(x: cx - dot / 2, y: cy - dot / 2, width: dot, height: dot)
            let color = (i % 2 == 0) ? dotBlue : dotRed
            drawRing(in: circleRect, color: color, ctx: ctx)
        }
    }

    private static func drawRing(in rect: CGRect, color: UIColor, ctx: CGContext) {
        let outer = UIBezierPath(ovalIn: rect)
        color.setFill()
        outer.fill()
        let inner = UIBezierPath(ovalIn: rect.insetBy(dx: rect.width * 0.30, dy: rect.height * 0.30))
        UIColor.white.setFill()
        inner.fill()
        let mid = UIBezierPath(ovalIn: rect.insetBy(dx: rect.width * 0.40, dy: rect.height * 0.40))
        color.withAlphaComponent(0.8).setFill()
        mid.fill()
    }

    private static func drawBamboo(count: Int, in rect: CGRect, ctx: CGContext) {
        let n = max(1, min(9, count))
        if n == 1 {
            // A single bamboo often drawn as a "bird"; keep it as a stylised stick.
            drawStick(in: rect.insetBy(dx: rect.width * 0.35, dy: rect.height * 0.05), ctx: ctx)
            return
        }
        let positions = gridPositions(for: n)
        let cols = positions.map { $0.x }.max().map { Int($0) + 1 } ?? 1
        let rows = positions.map { $0.y }.max().map { Int($0) + 1 } ?? 1
        let cellW = rect.width / CGFloat(cols)
        let cellH = rect.height / CGFloat(rows)
        for p in positions {
            let stickRect = CGRect(x: rect.minX + p.x * cellW + cellW * 0.30,
                                   y: rect.minY + p.y * cellH + cellH * 0.08,
                                   width: cellW * 0.40,
                                   height: cellH * 0.84)
            drawStick(in: stickRect, ctx: ctx)
        }
    }

    private static func drawStick(in rect: CGRect, ctx: CGContext) {
        let path = UIBezierPath(roundedRect: rect, cornerRadius: rect.width * 0.4)
        bambooGreen.setFill()
        path.fill()
        // Node line across the middle.
        let node = UIBezierPath()
        node.move(to: CGPoint(x: rect.minX, y: rect.midY))
        node.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        UIColor.white.withAlphaComponent(0.7).setStroke()
        node.lineWidth = max(1, rect.width * 0.12)
        node.stroke()
    }

    private static func drawCharacters(value: Int, in rect: CGRect, ctx: CGContext) {
        let n = max(1, min(9, value))
        // Top: the number as a Chinese numeral. Bottom: 萬.
        let numerals = ["一","二","三","四","五","六","七","八","九"]
        let top = CGRect(x: rect.minX, y: rect.minY, width: rect.width, height: rect.height * 0.5)
        let bottom = CGRect(x: rect.minX, y: rect.midY, width: rect.width, height: rect.height * 0.5)
        drawGlyph(numerals[safe: n - 1] ?? "一", color: dotBlue, in: top)
        drawGlyph("萬", color: dotRed, in: bottom)
    }

    private static func drawDragon(value: Int, in rect: CGRect, ctx: CGContext) {
        switch value {
        case 0: drawGlyph("中", color: dotRed, in: rect)
        case 1: drawGlyph("發", color: bambooGreen, in: rect)
        default:
            // White dragon: a blue double frame.
            let r = rect.insetBy(dx: rect.width * 0.14, dy: rect.height * 0.10)
            let path = UIBezierPath(roundedRect: r, cornerRadius: r.width * 0.10)
            dotBlue.setStroke()
            path.lineWidth = max(2, r.width * 0.06)
            path.stroke()
            let diag = UIBezierPath()
            diag.move(to: CGPoint(x: r.minX, y: r.maxY))
            diag.addLine(to: CGPoint(x: r.maxX, y: r.minY))
            diag.stroke()
        }
    }

    /// Draws a centered glyph, scaled to fit the rect.
    private static func drawGlyph(_ text: String, color: UIColor, in rect: CGRect) {
        let fontSize = min(rect.width, rect.height) * 0.92
        let font = UIFont.systemFont(ofSize: fontSize, weight: .bold)
        let style = NSMutableParagraphStyle()
        style.alignment = .center
        let attrs: [NSAttributedString.Key: Any] = [
            .font: font,
            .foregroundColor: color,
            .paragraphStyle: style
        ]
        let size = (text as NSString).size(withAttributes: attrs)
        let origin = CGPoint(x: rect.midX - size.width / 2,
                             y: rect.midY - size.height / 2)
        (text as NSString).draw(at: origin, withAttributes: attrs)
    }

    // MARK: - Layout helpers

    /// Returns grid coordinates (col,row) for standard dot/bamboo arrangements.
    private static func gridPositions(for n: Int) -> [CGPoint] {
        switch n {
        case 1: return [p(0,0)]
        case 2: return [p(0,0), p(0,1)]
        case 3: return [p(0,0), p(1,1), p(2,2)]
        case 4: return [p(0,0), p(1,0), p(0,1), p(1,1)]
        case 5: return [p(0,0), p(2,0), p(1,1), p(0,2), p(2,2)]
        case 6: return [p(0,0), p(1,0), p(0,1), p(1,1), p(0,2), p(1,2)]
        case 7: return [p(0,0), p(1,0), p(2,0), p(0,1), p(1,1), p(0,2), p(1,2)]
        case 8: return [p(0,0), p(1,0), p(0,1), p(1,1), p(0,2), p(1,2), p(0,3), p(1,3)]
        default: return [p(0,0), p(1,0), p(2,0), p(0,1), p(1,1), p(2,1), p(0,2), p(1,2), p(2,2)]
        }
    }

    private static func p(_ x: Int, _ y: Int) -> CGPoint { CGPoint(x: x, y: y) }
}
