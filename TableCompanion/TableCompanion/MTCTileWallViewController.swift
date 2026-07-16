//
//  MTCTileWallViewController.swift
//  MahjongTableCompanion
//
//  Tile Wall Tracker: a graphical record of the starting break position,
//  the dora indicator tile and remaining wall count, plus free-form notes.
//  State persists via UserDefaults.
//

import UIKit

final class MTCTileWallViewController: MTCBaseViewController {

    private let settings = MTCSettings.shared

    private let wallGrid = UIView()
    private var wallTiles: [MTCTileView] = []
    private let doraTile = MTCTileView(tile: MTCTile(.dragon, 0))
    private let remainingLabel = UILabel.mtc("", font: MTCTheme.title(30))
    private let notesField = UITextView()
    private let startSlider = UISlider()
    private let startLabel = UILabel.mtc("", font: MTCTheme.body(14), color: MTCTheme.textSecondary)

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Tile Wall Tracker"
        buildLayout()
        refresh()
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        settings.tileWallNotes = notesField.text
    }

    private func buildLayout() {
        let scroll = UIScrollView()
        scroll.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scroll)
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 18
        stack.translatesAutoresizingMaskIntoConstraints = false
        scroll.addSubview(stack)
        let inset = MTCTheme.screenInset
        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: view.topAnchor),
            scroll.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            stack.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor, constant: 16),
            stack.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor, constant: -28),
            stack.leadingAnchor.constraint(equalTo: scroll.frameLayoutGuide.leadingAnchor, constant: inset),
            stack.trailingAnchor.constraint(equalTo: scroll.frameLayoutGuide.trailingAnchor, constant: -inset)
        ])

        // Wall visualization (a ring of tile edges).
        stack.addArrangedSubview(MTCSectionHeader("Wall Break Position", tile: MTCTile(.back, 0)))
        let wallCard = MTCGlassCardView()
        wallGrid.translatesAutoresizingMaskIntoConstraints = false
        wallCard.contentView.addSubview(wallGrid)
        NSLayoutConstraint.activate([
            wallGrid.topAnchor.constraint(equalTo: wallCard.contentView.topAnchor, constant: 16),
            wallGrid.bottomAnchor.constraint(equalTo: wallCard.contentView.bottomAnchor, constant: -16),
            wallGrid.leadingAnchor.constraint(equalTo: wallCard.contentView.leadingAnchor, constant: 16),
            wallGrid.trailingAnchor.constraint(equalTo: wallCard.contentView.trailingAnchor, constant: -16),
            wallGrid.heightAnchor.constraint(equalToConstant: 64)
        ])
        buildWallRow()
        stack.addArrangedSubview(wallCard)

        // Start position slider (0-17, break point).
        startSlider.minimumValue = 0
        startSlider.maximumValue = 17
        startSlider.value = Float(settings.startPosition)
        startSlider.minimumTrackTintColor = MTCTheme.gold
        startSlider.addTarget(self, action: #selector(startChanged(_:)), for: .valueChanged)
        let sliderCard = MTCGlassCardView()
        let sliderStack = UIStackView(arrangedSubviews: [startLabel, startSlider])
        sliderStack.axis = .vertical
        sliderStack.spacing = 8
        sliderStack.translatesAutoresizingMaskIntoConstraints = false
        sliderCard.contentView.addSubview(sliderStack)
        NSLayoutConstraint.activate([
            sliderStack.topAnchor.constraint(equalTo: sliderCard.contentView.topAnchor, constant: 12),
            sliderStack.bottomAnchor.constraint(equalTo: sliderCard.contentView.bottomAnchor, constant: -12),
            sliderStack.leadingAnchor.constraint(equalTo: sliderCard.contentView.leadingAnchor, constant: 16),
            sliderStack.trailingAnchor.constraint(equalTo: sliderCard.contentView.trailingAnchor, constant: -16)
        ])
        stack.addArrangedSubview(sliderCard)

        // Dora indicator.
        stack.addArrangedSubview(MTCSectionHeader("Dora Indicator", tile: MTCTile(.dragon, 1)))
        let doraCard = MTCGlassCardView()
        doraTile.translatesAutoresizingMaskIntoConstraints = false
        let doraButton = MTCPrimaryButton(title: "Flip New Indicator")
        doraButton.addTarget(self, action: #selector(flipDora), for: .touchUpInside)
        doraButton.translatesAutoresizingMaskIntoConstraints = false
        doraCard.contentView.addSubview(doraTile)
        doraCard.contentView.addSubview(doraButton)
        NSLayoutConstraint.activate([
            doraTile.leadingAnchor.constraint(equalTo: doraCard.contentView.leadingAnchor, constant: 20),
            doraTile.topAnchor.constraint(equalTo: doraCard.contentView.topAnchor, constant: 16),
            doraTile.bottomAnchor.constraint(equalTo: doraCard.contentView.bottomAnchor, constant: -16),
            doraTile.widthAnchor.constraint(equalToConstant: 52),
            doraTile.heightAnchor.constraint(equalToConstant: MTCTileRenderer.height(forWidth: 52)),
            doraButton.leadingAnchor.constraint(equalTo: doraTile.trailingAnchor, constant: 18),
            doraButton.trailingAnchor.constraint(equalTo: doraCard.contentView.trailingAnchor, constant: -16),
            doraButton.centerYAnchor.constraint(equalTo: doraCard.contentView.centerYAnchor)
        ])
        stack.addArrangedSubview(doraCard)

        // Remaining wall count.
        stack.addArrangedSubview(MTCSectionHeader("Remaining Wall"))
        let countCard = MTCGlassCardView()
        let minus = UIButton(type: .system)
        minus.setImage(UIImage(systemName: "minus.circle.fill"), for: .normal)
        minus.tintColor = MTCTheme.gold
        minus.addTarget(self, action: #selector(minusWall), for: .touchUpInside)
        let plus = UIButton(type: .system)
        plus.setImage(UIImage(systemName: "plus.circle.fill"), for: .normal)
        plus.tintColor = MTCTheme.gold
        plus.addTarget(self, action: #selector(plusWall), for: .touchUpInside)
        remainingLabel.textAlignment = .center
        let countRow = UIStackView(arrangedSubviews: [minus, remainingLabel, plus])
        countRow.axis = .horizontal
        countRow.distribution = .fillEqually
        countRow.translatesAutoresizingMaskIntoConstraints = false
        countCard.contentView.addSubview(countRow)
        NSLayoutConstraint.activate([
            countRow.topAnchor.constraint(equalTo: countCard.contentView.topAnchor, constant: 12),
            countRow.bottomAnchor.constraint(equalTo: countCard.contentView.bottomAnchor, constant: -12),
            countRow.leadingAnchor.constraint(equalTo: countCard.contentView.leadingAnchor, constant: 16),
            countRow.trailingAnchor.constraint(equalTo: countCard.contentView.trailingAnchor, constant: -16)
        ])
        stack.addArrangedSubview(countCard)

        // Notes.
        stack.addArrangedSubview(MTCSectionHeader("Wall Notes"))
        notesField.text = settings.tileWallNotes
        notesField.backgroundColor = .clear
        notesField.textColor = MTCTheme.textPrimary
        notesField.font = MTCTheme.body(15)
        notesField.translatesAutoresizingMaskIntoConstraints = false
        let notesCard = MTCGlassCardView()
        notesCard.contentView.addSubview(notesField)
        NSLayoutConstraint.activate([
            notesField.topAnchor.constraint(equalTo: notesCard.contentView.topAnchor, constant: 8),
            notesField.bottomAnchor.constraint(equalTo: notesCard.contentView.bottomAnchor, constant: -8),
            notesField.leadingAnchor.constraint(equalTo: notesCard.contentView.leadingAnchor, constant: 12),
            notesField.trailingAnchor.constraint(equalTo: notesCard.contentView.trailingAnchor, constant: -12),
            notesCard.heightAnchor.constraint(greaterThanOrEqualToConstant: 90)
        ])
        stack.addArrangedSubview(notesCard)
    }

    private func buildWallRow() {
        wallTiles.forEach { $0.removeFromSuperview() }
        wallTiles = []
        let count = 18
        let spacing: CGFloat = 2
        let row = UIStackView()
        row.axis = .horizontal
        row.spacing = spacing
        row.distribution = .fillEqually
        row.translatesAutoresizingMaskIntoConstraints = false
        for _ in 0..<count {
            let t = MTCTileView(tile: .back)
            wallTiles.append(t)
            row.addArrangedSubview(t)
        }
        wallGrid.addSubview(row)
        NSLayoutConstraint.activate([
            row.topAnchor.constraint(equalTo: wallGrid.topAnchor),
            row.bottomAnchor.constraint(equalTo: wallGrid.bottomAnchor),
            row.leadingAnchor.constraint(equalTo: wallGrid.leadingAnchor),
            row.trailingAnchor.constraint(equalTo: wallGrid.trailingAnchor)
        ])
    }

    // MARK: Refresh

    private func refresh() {
        let start = settings.startPosition
        startLabel.text = "Break at stack \(start + 1) of 18"
        for (i, t) in wallTiles.enumerated() {
            // Highlight the break tile with a face; others show backs.
            if i == start {
                t.tile = MTCTile(.wind, 0)
                t.alpha = 1.0
            } else {
                t.tile = .back
                t.alpha = i < start ? 0.4 : 1.0
            }
        }
        let dora = settings.doraIndicator
        if dora >= 0 {
            doraTile.tile = doraTileFor(index: dora)
        } else {
            doraTile.tile = .back
        }
        remainingLabel.text = "\(settings.wallRemaining) tiles"
    }

    private func doraTileFor(index: Int) -> MTCTile {
        // Cycle through a representative set of faces.
        let faces: [MTCTile] = [
            MTCTile(.dots, 3), MTCTile(.bamboo, 7), MTCTile(.characters, 4),
            MTCTile(.wind, 1), MTCTile(.dragon, 0), MTCTile(.dots, 9)
        ]
        return faces[index % faces.count]
    }

    // MARK: Actions

    @objc private func startChanged(_ sender: UISlider) {
        settings.startPosition = Int(sender.value.rounded())
        refresh()
    }

    @objc private func flipDora() {
        let next = (settings.doraIndicator + 1) % 6
        settings.doraIndicator = next
        refresh()
    }

    @objc private func plusWall() {
        settings.wallRemaining = min(136, settings.wallRemaining + 1)
        refresh()
    }
    @objc private func minusWall() {
        settings.wallRemaining = max(0, settings.wallRemaining - 1)
        refresh()
    }
}
