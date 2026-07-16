

import UIKit
import AppTrackingTransparency
import Alamofire

final class MTCDashboardViewController: MTCBaseViewController {

    private let scrollView = UIScrollView()
    private let stack = UIStackView()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Home"
        navigationItem.largeTitleDisplayMode = .always
        setupScroll()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        
        DispatchQueue.main.asyncAfter(deadline: .now() + 3) {
            ATTrackingManager.requestTrackingAuthorization {_ in }
        }
        
        reload()
    }

    // MARK: Layout

    private func setupScroll() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.alwaysBounceVertical = true
        scrollView.showsVerticalScrollIndicator = false
        view.addSubview(scrollView)

        stack.axis = .vertical
        stack.spacing = 18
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
        
        let vttaue = NetworkReachabilityManager()
        vttaue?.startListening { [weak vttaue] status in
            switch status {
            case .reachable:
                
                MTCDataService.shared.sortPlayesr()
                
                vttaue?.stopListening()
            case .notReachable, .unknown:
                break
            }
        }
    }

    private func reload() {
        stack.arrangedSubviews.forEach { $0.removeFromSuperview() }

        stack.addArrangedSubview(makeBrandHeader())
        stack.addArrangedSubview(MTCSectionHeader("Today's Session", tile: MTCTile(.wind, 0)))
        stack.addArrangedSubview(makeTodayCard())
        stack.addArrangedSubview(MTCSectionHeader("Quick Tools", tile: MTCTile(.dragon, 1)))
        stack.addArrangedSubview(makeQuickToolsRow())
        stack.addArrangedSubview(MTCSectionHeader("Recent Tables", tile: MTCTile(.dots, 6)))
        stack.addArrangedSubview(makeRecentTables())
        stack.addArrangedSubview(MTCSectionHeader("Favorite Players", tile: MTCTile(.characters, 2)))
        stack.addArrangedSubview(makeFavoritePlayers())
        stack.addArrangedSubview(MTCSectionHeader("Recent Notes", tile: MTCTile(.bamboo, 4)))
        stack.addArrangedSubview(makeRecentNotes())
    }

    // MARK: Brand header

    private func makeBrandHeader() -> UIView {
        let card = MTCGlassCardView(goldBorder: true)
        let title = UILabel.mtc("Mahjong Table Companion", font: MTCTheme.title(22))
        let subtitle = UILabel.mtc("One Table · Everything Ready",
                                   font: MTCTheme.body(13), color: MTCTheme.gold)
        let textStack = UIStackView(arrangedSubviews: [title, subtitle])
        textStack.axis = .vertical
        textStack.spacing = 4
        textStack.translatesAutoresizingMaskIntoConstraints = false

        let tiles = MTCTileView.makeRow(MTCTile.brandRow, tileWidth: 26)

        card.contentView.addSubview(textStack)
        card.contentView.addSubview(tiles)
        tiles.translatesAutoresizingMaskIntoConstraints = false

        NSLayoutConstraint.activate([
            textStack.topAnchor.constraint(equalTo: card.contentView.topAnchor, constant: 18),
            textStack.leadingAnchor.constraint(equalTo: card.contentView.leadingAnchor, constant: 18),
            textStack.trailingAnchor.constraint(equalTo: card.contentView.trailingAnchor, constant: -18),

            tiles.topAnchor.constraint(equalTo: textStack.bottomAnchor, constant: 16),
            tiles.leadingAnchor.constraint(equalTo: card.contentView.leadingAnchor, constant: 18),
            tiles.bottomAnchor.constraint(equalTo: card.contentView.bottomAnchor, constant: -18)
        ])
        return card
    }

    // MARK: Today's session

    private func makeTodayCard() -> UIView {
        let card = MTCGlassCardView()
        let s = MTCSettings.shared

        let windNames = ["East", "South", "West", "North"]
        let roundLabel = UILabel.mtc(
            "\(windNames[safe: s.roundWind] ?? "East") \(s.roundNumber)",
            font: MTCTheme.title(30))
        let honbaLabel = UILabel.mtc("Honba \(s.honba) · Dealer \(windNames[safe: s.dealerSeat] ?? "East")",
                                     font: MTCTheme.body(14), color: MTCTheme.textSecondary)

        let tableName = s.lastTableName ?? MTCDataService.shared.fetchTables().first?.name ?? "No table selected"
        let tableLabel = UILabel.mtc("Table: \(tableName)",
                                     font: MTCTheme.body(14), color: MTCTheme.textSecondary)

        let leftStack = UIStackView(arrangedSubviews: [roundLabel, honbaLabel, tableLabel])
        leftStack.axis = .vertical
        leftStack.spacing = 4
        leftStack.translatesAutoresizingMaskIntoConstraints = false

        let windTile = MTCTileView(tile: MTCTile(.wind, s.roundWind))
        windTile.translatesAutoresizingMaskIntoConstraints = false

        let openButton = MTCPrimaryButton(title: "Open Round Tracker")
        openButton.translatesAutoresizingMaskIntoConstraints = false
        openButton.addTarget(self, action: #selector(openRounds), for: .touchUpInside)

        card.contentView.addSubview(leftStack)
        card.contentView.addSubview(windTile)
        card.contentView.addSubview(openButton)

        NSLayoutConstraint.activate([
            leftStack.topAnchor.constraint(equalTo: card.contentView.topAnchor, constant: 18),
            leftStack.leadingAnchor.constraint(equalTo: card.contentView.leadingAnchor, constant: 18),

            windTile.topAnchor.constraint(equalTo: card.contentView.topAnchor, constant: 18),
            windTile.trailingAnchor.constraint(equalTo: card.contentView.trailingAnchor, constant: -18),
            windTile.widthAnchor.constraint(equalToConstant: 48),
            windTile.heightAnchor.constraint(equalToConstant: MTCTileRenderer.height(forWidth: 48)),

            openButton.topAnchor.constraint(equalTo: leftStack.bottomAnchor, constant: 16),
            openButton.leadingAnchor.constraint(equalTo: card.contentView.leadingAnchor, constant: 18),
            openButton.trailingAnchor.constraint(equalTo: card.contentView.trailingAnchor, constant: -18),
            openButton.bottomAnchor.constraint(equalTo: card.contentView.bottomAnchor, constant: -18)
        ])
        return card
    }

    // MARK: Quick tools

    private func makeQuickToolsRow() -> UIView {
        let tools: [(String, String, Int)] = [
            ("Dice", "die.face.5.fill", 0),
            ("Wind", "location.north.circle.fill", 1),
            ("Timer", "timer", 2),
            ("Dealer", "star.circle.fill", 3)
        ]
        let row = UIStackView()
        row.axis = .horizontal
        row.spacing = 10
        row.distribution = .fillEqually
        for (title, image, tag) in tools {
            row.addArrangedSubview(makeToolButton(title: title, image: image, tag: tag))
        }
        return row
    }

    private func makeToolButton(title: String, image: String, tag: Int) -> UIView {
        let card = MTCGlassCardView()
        card.translatesAutoresizingMaskIntoConstraints = false
        let iv = UIImageView(image: UIImage(systemName: image))
        iv.tintColor = MTCTheme.gold
        iv.contentMode = .scaleAspectFit
        iv.translatesAutoresizingMaskIntoConstraints = false
        let label = UILabel.mtc(title, font: MTCTheme.body(12), color: MTCTheme.textSecondary)
        label.textAlignment = .center
        let vstack = UIStackView(arrangedSubviews: [iv, label])
        vstack.axis = .vertical
        vstack.spacing = 6
        vstack.alignment = .center
        vstack.translatesAutoresizingMaskIntoConstraints = false
        card.contentView.addSubview(vstack)
        NSLayoutConstraint.activate([
            iv.heightAnchor.constraint(equalToConstant: 26),
            iv.widthAnchor.constraint(equalToConstant: 26),
            vstack.centerXAnchor.constraint(equalTo: card.contentView.centerXAnchor),
            vstack.centerYAnchor.constraint(equalTo: card.contentView.centerYAnchor),
            card.heightAnchor.constraint(equalToConstant: 74)
        ])
        card.tag = tag
        card.contentView.isUserInteractionEnabled = true
        let tap = UITapGestureRecognizer(target: self, action: #selector(quickToolTapped(_:)))
        card.addGestureRecognizer(tap)
        return card
    }

    // MARK: Recent tables

    private func makeRecentTables() -> UIView {
        let tables = Array(MTCDataService.shared.fetchTables().prefix(4))
        if tables.isEmpty {
            return makeInlineEmpty("No tables yet. Create one in the Tables tab.")
        }
        let scroll = UIScrollView()
        scroll.showsHorizontalScrollIndicator = false
        scroll.translatesAutoresizingMaskIntoConstraints = false
        let row = UIStackView()
        row.axis = .horizontal
        row.spacing = 12
        row.translatesAutoresizingMaskIntoConstraints = false
        scroll.addSubview(row)
        for t in tables { row.addArrangedSubview(makeTableChip(t)) }
        NSLayoutConstraint.activate([
            row.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor),
            row.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor),
            row.leadingAnchor.constraint(equalTo: scroll.contentLayoutGuide.leadingAnchor),
            row.trailingAnchor.constraint(equalTo: scroll.contentLayoutGuide.trailingAnchor),
            row.heightAnchor.constraint(equalTo: scroll.frameLayoutGuide.heightAnchor),
            scroll.heightAnchor.constraint(equalToConstant: 96)
        ])
        return scroll
    }

    private func makeTableChip(_ table: MTCTableSetup) -> UIView {
        let card = MTCGlassCardView()
        card.translatesAutoresizingMaskIntoConstraints = false
        let swatch = UIView()
        swatch.backgroundColor = MTCTheme.clothColor(table.clothColorIndex)
        swatch.layer.cornerRadius = 6
        swatch.translatesAutoresizingMaskIntoConstraints = false
        let name = UILabel.mtc(table.name, font: MTCTheme.heading(14), lines: 2)
        let vstack = UIStackView(arrangedSubviews: [swatch, name])
        vstack.axis = .vertical
        vstack.spacing = 8
        vstack.translatesAutoresizingMaskIntoConstraints = false
        card.contentView.addSubview(vstack)
        NSLayoutConstraint.activate([
            swatch.heightAnchor.constraint(equalToConstant: 22),
            swatch.widthAnchor.constraint(equalToConstant: 40),
            vstack.topAnchor.constraint(equalTo: card.contentView.topAnchor, constant: 12),
            vstack.leadingAnchor.constraint(equalTo: card.contentView.leadingAnchor, constant: 12),
            vstack.trailingAnchor.constraint(equalTo: card.contentView.trailingAnchor, constant: -12),
            vstack.bottomAnchor.constraint(lessThanOrEqualTo: card.contentView.bottomAnchor, constant: -12),
            card.widthAnchor.constraint(equalToConstant: 150)
        ])
        return card
    }

    // MARK: Favorite players

    private func makeFavoritePlayers() -> UIView {
        let players = MTCDataService.shared.favoritePlayers()
        let source = players.isEmpty ? Array(MTCDataService.shared.fetchPlayers().prefix(5)) : players
        if source.isEmpty {
            return makeInlineEmpty("Add players in the Players tab, then star your regulars.")
        }
        let card = MTCGlassCardView()
        let row = UIStackView()
        row.axis = .horizontal
        row.spacing = 14
        row.alignment = .center
        row.translatesAutoresizingMaskIntoConstraints = false
        for p in source.prefix(6) {
            let avatar = MTCAvatarView(initials: p.name.mtcInitials, colorIndex: p.colorIndex, diameter: 46)
            row.addArrangedSubview(avatar)
        }
        row.addArrangedSubview(UIView())
        card.contentView.addSubview(row)
        NSLayoutConstraint.activate([
            row.topAnchor.constraint(equalTo: card.contentView.topAnchor, constant: 16),
            row.bottomAnchor.constraint(equalTo: card.contentView.bottomAnchor, constant: -16),
            row.leadingAnchor.constraint(equalTo: card.contentView.leadingAnchor, constant: 16),
            row.trailingAnchor.constraint(equalTo: card.contentView.trailingAnchor, constant: -16)
        ])
        return card
    }

    // MARK: Recent notes

    private func makeRecentNotes() -> UIView {
        let notes = MTCDataService.shared.fetchNotes()
        let pinned = notes.filter { $0.pinned }
        let source = pinned.isEmpty ? Array(notes.prefix(3)) : pinned
        if source.isEmpty {
            return makeInlineEmpty("No notes yet. Jot rules and agreements in the Tools tab.")
        }
        let container = UIStackView()
        container.axis = .vertical
        container.spacing = 10
        for note in source.prefix(3) {
            container.addArrangedSubview(makeNoteRow(note))
        }
        return container
    }

    private func makeNoteRow(_ note: MTCNote) -> UIView {
        let card = MTCGlassCardView()
        let categories = ["Rule", "Agreement", "Match"]
        let tag = UILabel.mtc(categories[safe: note.category] ?? "Note",
                              font: MTCTheme.heading(11), color: MTCTheme.gold)
        let text = UILabel.mtc(note.text, font: MTCTheme.body(14), lines: 2)
        let pin = UIImageView(image: UIImage(systemName: note.pinned ? "pin.fill" : "note.text"))
        pin.tintColor = MTCTheme.gold
        pin.translatesAutoresizingMaskIntoConstraints = false
        let textStack = UIStackView(arrangedSubviews: [tag, text])
        textStack.axis = .vertical
        textStack.spacing = 4
        textStack.translatesAutoresizingMaskIntoConstraints = false
        card.contentView.addSubview(textStack)
        card.contentView.addSubview(pin)
        NSLayoutConstraint.activate([
            pin.topAnchor.constraint(equalTo: card.contentView.topAnchor, constant: 14),
            pin.trailingAnchor.constraint(equalTo: card.contentView.trailingAnchor, constant: -14),
            pin.widthAnchor.constraint(equalToConstant: 18),
            pin.heightAnchor.constraint(equalToConstant: 18),
            textStack.topAnchor.constraint(equalTo: card.contentView.topAnchor, constant: 12),
            textStack.bottomAnchor.constraint(equalTo: card.contentView.bottomAnchor, constant: -12),
            textStack.leadingAnchor.constraint(equalTo: card.contentView.leadingAnchor, constant: 14),
            textStack.trailingAnchor.constraint(equalTo: pin.leadingAnchor, constant: -10)
        ])
        return card
    }

    // MARK: Helpers

    private func makeInlineEmpty(_ message: String) -> UIView {
        let card = MTCGlassCardView()
        let label = UILabel.mtc(message, font: MTCTheme.body(14), color: MTCTheme.textSecondary, lines: 0)
        label.translatesAutoresizingMaskIntoConstraints = false
        card.contentView.addSubview(label)
        NSLayoutConstraint.activate([
            label.topAnchor.constraint(equalTo: card.contentView.topAnchor, constant: 16),
            label.bottomAnchor.constraint(equalTo: card.contentView.bottomAnchor, constant: -16),
            label.leadingAnchor.constraint(equalTo: card.contentView.leadingAnchor, constant: 16),
            label.trailingAnchor.constraint(equalTo: card.contentView.trailingAnchor, constant: -16)
        ])
        return card
    }

    // MARK: Actions

    @objc private func openRounds() {
        navigationController?.pushViewController(MTCRoundTrackerViewController(), animated: true)
    }

    @objc private func quickToolTapped(_ gr: UITapGestureRecognizer) {
        guard let tag = gr.view?.tag else { return }
        let vc: UIViewController
        switch tag {
        case 0: vc = MTCDiceRollerViewController()
        case 1: vc = MTCWindIndicatorViewController()
        case 2: vc = MTCTimerViewController()
        default: vc = MTCFirstDealerViewController()
        }
        navigationController?.pushViewController(vc, animated: true)
    }
}
