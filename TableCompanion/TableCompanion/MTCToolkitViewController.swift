//
//  MTCToolkitViewController.swift
//  MahjongTableCompanion
//
//  Tools hub: entry points to the four standalone utilities plus Round
//  Tracker, Tile Wall Tracker and Table Notes.
//

import UIKit

final class MTCToolkitViewController: MTCBaseViewController {

    private let scrollView = UIScrollView()
    private let stack = UIStackView()

    private struct Entry {
        let title: String
        let subtitle: String
        let systemImage: String
        let make: () -> UIViewController
    }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Tools"
        buildLayout()
    }

    private func buildLayout() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.alwaysBounceVertical = true
        view.addSubview(scrollView)
        stack.axis = .vertical
        stack.spacing = 14
        stack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(stack)

        let inset = MTCTheme.screenInset
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            stack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 12),
            stack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -28),
            stack.leadingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.leadingAnchor, constant: inset),
            stack.trailingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.trailingAnchor, constant: -inset)
        ])

        stack.addArrangedSubview(MTCSectionHeader("Game Management", tile: MTCTile(.wind, 0)))
        addEntries([
            Entry(title: "Round Tracker", subtitle: "East/South rounds, dealer & honba",
                  systemImage: "arrow.triangle.2.circlepath") { MTCRoundTrackerViewController() },
            Entry(title: "Tile Wall Tracker", subtitle: "Start position, dora & wall count",
                  systemImage: "square.stack.3d.up.fill") { MTCTileWallViewController() },
            Entry(title: "Table Notes", subtitle: "Rules, agreements & match notes",
                  systemImage: "note.text") { MTCNotesViewController() }
        ])

        stack.addArrangedSubview(MTCSectionHeader("Quick Utilities", tile: MTCTile(.dragon, 1)))
        addEntries([
            Entry(title: "Dice Roller", subtitle: "Roll two dice",
                  systemImage: "die.face.5.fill") { MTCDiceRollerViewController() },
            Entry(title: "Wind Indicator", subtitle: "Show the four seat winds",
                  systemImage: "location.north.circle.fill") { MTCWindIndicatorViewController() },
            Entry(title: "Timer", subtitle: "Count down each hand",
                  systemImage: "timer") { MTCTimerViewController() },
            Entry(title: "Random First Dealer", subtitle: "Draw who starts as East",
                  systemImage: "star.circle.fill") { MTCFirstDealerViewController() }
        ])
    }

    private func addEntries(_ entries: [Entry]) {
        for entry in entries {
            stack.addArrangedSubview(makeCard(entry))
        }
    }

    private func makeCard(_ entry: Entry) -> UIView {
        let card = MTCGlassCardView()
        let icon = UIImageView(image: UIImage(systemName: entry.systemImage))
        icon.tintColor = MTCTheme.gold
        icon.contentMode = .scaleAspectFit
        icon.translatesAutoresizingMaskIntoConstraints = false

        let title = UILabel.mtc(entry.title, font: MTCTheme.heading(17))
        let subtitle = UILabel.mtc(entry.subtitle, font: MTCTheme.body(13), color: MTCTheme.textSecondary, lines: 2)
        let textStack = UIStackView(arrangedSubviews: [title, subtitle])
        textStack.axis = .vertical
        textStack.spacing = 3
        textStack.translatesAutoresizingMaskIntoConstraints = false

        let chevron = UIImageView(image: UIImage(systemName: "chevron.right"))
        chevron.tintColor = MTCTheme.textTertiary
        chevron.translatesAutoresizingMaskIntoConstraints = false

        card.contentView.addSubview(icon)
        card.contentView.addSubview(textStack)
        card.contentView.addSubview(chevron)

        NSLayoutConstraint.activate([
            icon.leadingAnchor.constraint(equalTo: card.contentView.leadingAnchor, constant: 16),
            icon.centerYAnchor.constraint(equalTo: card.contentView.centerYAnchor),
            icon.widthAnchor.constraint(equalToConstant: 30),
            icon.heightAnchor.constraint(equalToConstant: 30),

            textStack.leadingAnchor.constraint(equalTo: icon.trailingAnchor, constant: 14),
            textStack.topAnchor.constraint(equalTo: card.contentView.topAnchor, constant: 16),
            textStack.bottomAnchor.constraint(equalTo: card.contentView.bottomAnchor, constant: -16),
            textStack.trailingAnchor.constraint(equalTo: chevron.leadingAnchor, constant: -10),

            chevron.trailingAnchor.constraint(equalTo: card.contentView.trailingAnchor, constant: -16),
            chevron.centerYAnchor.constraint(equalTo: card.contentView.centerYAnchor),
            chevron.widthAnchor.constraint(equalToConstant: 12)
        ])

        card.isUserInteractionEnabled = true
        let tap = MTCTapGesture(target: self, action: #selector(cardTapped(_:)))
        tap.factory = entry.make
        card.addGestureRecognizer(tap)
        return card
    }

    @objc private func cardTapped(_ gr: MTCTapGesture) {
        guard let vc = gr.factory?() else { return }
        navigationController?.pushViewController(vc, animated: true)
    }
}

/// A tap gesture that carries a view-controller factory closure.
final class MTCTapGesture: UITapGestureRecognizer {
    var factory: (() -> UIViewController)?
}
