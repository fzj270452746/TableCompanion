//
//  MTCUIComponents.swift
//  MahjongTableCompanion
//
//  Small reusable UIKit building blocks shared across screens.
//

import UIKit

// MARK: - Base view controller

/// A view controller with the signature table background applied and a
/// large-title-friendly scroll layout helper.
class MTCBaseViewController: UIViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        MTCTheme.applyTableBackground(to: view)
        view.tintColor = MTCTheme.gold
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        view.mtcLayoutTableBackground()
    }

    override var preferredStatusBarStyle: UIStatusBarStyle { .lightContent }
}

// MARK: - Primary gold button

final class MTCPrimaryButton: UIButton {

    init(title: String) {
        super.init(frame: .zero)
        configure(title: title)
    }
    required init?(coder: NSCoder) {
        super.init(coder: coder)
        configure(title: "")
    }

    private func configure(title: String) {
        setTitle(title, for: .normal)
        setTitleColor(MTCTheme.tableGreenDark, for: .normal)
        titleLabel?.font = MTCTheme.heading(16)
        backgroundColor = MTCTheme.gold
        layer.cornerRadius = 14
        layer.cornerCurve = .continuous
        contentEdgeInsets = UIEdgeInsets(top: 14, left: 20, bottom: 14, right: 20)
    }

    override var isHighlighted: Bool {
        didSet { alpha = isHighlighted ? 0.85 : 1.0 }
    }
}

// MARK: - Section header label

final class MTCSectionHeader: UIStackView {

    private let titleLabel = UILabel()
    private let tileView = MTCTileView(tile: MTCTile(.dragon, 0))

    init(_ title: String, tile: MTCTile? = nil) {
        super.init(frame: .zero)
        axis = .horizontal
        spacing = 8
        alignment = .center

        if let tile = tile {
            tileView.tile = tile
            tileView.translatesAutoresizingMaskIntoConstraints = false
            tileView.widthAnchor.constraint(equalToConstant: 20).isActive = true
            tileView.heightAnchor.constraint(equalToConstant: MTCTileRenderer.height(forWidth: 20)).isActive = true
            addArrangedSubview(tileView)
        }

        titleLabel.text = title.uppercased()
        titleLabel.font = MTCTheme.heading(13)
        titleLabel.textColor = MTCTheme.gold
        // Letter spacing for a control-center feel.
        titleLabel.attributedText = NSAttributedString(
            string: title.uppercased(),
            attributes: [.kern: 1.5,
                         .foregroundColor: MTCTheme.gold,
                         .font: MTCTheme.heading(13)])
        addArrangedSubview(titleLabel)
    }

    required init(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
}

// MARK: - Empty state view

final class MTCEmptyStateView: UIView {

    init(message: String, tiles: [MTCTile] = MTCTile.brandRow) {
        super.init(frame: .zero)
        let stack = UIStackView()
        stack.axis = .vertical
        stack.alignment = .center
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false

        let row = MTCTileView.makeRow(Array(tiles.prefix(3)), tileWidth: 34)
        row.alpha = 0.85
        stack.addArrangedSubview(row)

        let label = UILabel()
        label.text = message
        label.textColor = MTCTheme.textSecondary
        label.font = MTCTheme.body(15)
        label.numberOfLines = 0
        label.textAlignment = .center
        stack.addArrangedSubview(label)

        addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerXAnchor.constraint(equalTo: centerXAnchor),
            stack.centerYAnchor.constraint(equalTo: centerYAnchor),
            stack.leadingAnchor.constraint(greaterThanOrEqualTo: leadingAnchor, constant: 32),
            stack.trailingAnchor.constraint(lessThanOrEqualTo: trailingAnchor, constant: -32)
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }
}

// MARK: - Label helpers

extension UILabel {
    static func mtc(_ text: String,
                    font: UIFont = MTCTheme.body(),
                    color: UIColor = MTCTheme.textPrimary,
                    lines: Int = 1) -> UILabel {
        let l = UILabel()
        l.text = text
        l.font = font
        l.textColor = color
        l.numberOfLines = lines
        return l
    }
}

// MARK: - Avatar chip

final class MTCAvatarView: UIView {
    private let label = UILabel()

    init(initials: String, colorIndex: Int, diameter: CGFloat = 44) {
        super.init(frame: .zero)
        translatesAutoresizingMaskIntoConstraints = false
        backgroundColor = MTCTheme.avatarColor(colorIndex)
        layer.cornerRadius = diameter / 2
        layer.borderWidth = 1.5
        layer.borderColor = UIColor(white: 1, alpha: 0.35).cgColor
        widthAnchor.constraint(equalToConstant: diameter).isActive = true
        heightAnchor.constraint(equalToConstant: diameter).isActive = true

        label.text = initials
        label.textColor = .white
        label.font = MTCTheme.heading(diameter * 0.36)
        label.textAlignment = .center
        label.translatesAutoresizingMaskIntoConstraints = false
        addSubview(label)
        NSLayoutConstraint.activate([
            label.centerXAnchor.constraint(equalTo: centerXAnchor),
            label.centerYAnchor.constraint(equalTo: centerYAnchor)
        ])
    }

    required init?(coder: NSCoder) { fatalError("init(coder:) has not been implemented") }

    func update(initials: String, colorIndex: Int) {
        label.text = initials
        backgroundColor = MTCTheme.avatarColor(colorIndex)
    }
}

// MARK: - String helper

extension String {
    /// Up to two uppercase initials from a name.
    var mtcInitials: String {
        let parts = split(separator: " ").prefix(2)
        let letters = parts.compactMap { $0.first }.map { String($0) }
        let joined = letters.joined().uppercased()
        if joined.isEmpty { return "?" }
        return joined
    }
}
