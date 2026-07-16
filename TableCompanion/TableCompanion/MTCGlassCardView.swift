//
//  MTCGlassCardView.swift
//  MahjongTableCompanion
//
//  Frosted-glass card surface used throughout the app. Uses a blur effect
//  view with a translucent overlay, hairline gold-tinted border and soft
//  drop shadow.
//

import UIKit

final class MTCGlassCardView: UIView {

    private let blurView = UIVisualEffectView(effect: UIBlurEffect(style: .dark))
    private let overlay = UIView()
    let contentView = UIView()

    /// When true, the border uses the champagne-gold tint (for featured cards).
    var goldBorder: Bool = false {
        didSet { layer.borderColor = (goldBorder ? MTCTheme.gold.withAlphaComponent(0.55)
                                                 : MTCTheme.glassStroke).cgColor }
    }

    init(goldBorder: Bool = false) {
        super.init(frame: .zero)
        self.goldBorder = goldBorder
        setup()
    }

    required init?(coder: NSCoder) {
        super.init(coder: coder)
        setup()
    }

    private func setup() {
        backgroundColor = .clear
        layer.cornerRadius = MTCTheme.cardRadius
        layer.cornerCurve = .continuous
        layer.borderWidth = 1
        layer.borderColor = (goldBorder ? MTCTheme.gold.withAlphaComponent(0.55)
                                        : MTCTheme.glassStroke).cgColor

        // Drop shadow (on the view itself, so it isn't clipped).
        layer.shadowColor = UIColor.black.cgColor
        layer.shadowOpacity = 0.28
        layer.shadowRadius = 14
        layer.shadowOffset = CGSize(width: 0, height: 8)

        blurView.translatesAutoresizingMaskIntoConstraints = false
        blurView.layer.cornerRadius = MTCTheme.cardRadius
        blurView.layer.cornerCurve = .continuous
        blurView.clipsToBounds = true
        addSubview(blurView)

        overlay.translatesAutoresizingMaskIntoConstraints = false
        overlay.backgroundColor = MTCTheme.glassFill
        blurView.contentView.addSubview(overlay)

        contentView.translatesAutoresizingMaskIntoConstraints = false
        blurView.contentView.addSubview(contentView)

        NSLayoutConstraint.activate([
            blurView.topAnchor.constraint(equalTo: topAnchor),
            blurView.bottomAnchor.constraint(equalTo: bottomAnchor),
            blurView.leadingAnchor.constraint(equalTo: leadingAnchor),
            blurView.trailingAnchor.constraint(equalTo: trailingAnchor),

            overlay.topAnchor.constraint(equalTo: blurView.contentView.topAnchor),
            overlay.bottomAnchor.constraint(equalTo: blurView.contentView.bottomAnchor),
            overlay.leadingAnchor.constraint(equalTo: blurView.contentView.leadingAnchor),
            overlay.trailingAnchor.constraint(equalTo: blurView.contentView.trailingAnchor),

            contentView.topAnchor.constraint(equalTo: blurView.contentView.topAnchor),
            contentView.bottomAnchor.constraint(equalTo: blurView.contentView.bottomAnchor),
            contentView.leadingAnchor.constraint(equalTo: blurView.contentView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: blurView.contentView.trailingAnchor)
        ])
    }
}
