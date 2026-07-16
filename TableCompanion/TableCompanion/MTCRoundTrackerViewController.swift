//
//  MTCRoundTrackerViewController.swift
//  MahjongTableCompanion
//
//  Round Tracker: manage the current wind round (East/South/West), hand
//  number (1-4), dealer seat and honba. Persisted via UserDefaults so the
//  dashboard's "Today's Session" stays in sync.
//

import UIKit

final class MTCRoundTrackerViewController: MTCBaseViewController {

    private let settings = MTCSettings.shared

    private let bigTile = MTCTileView(tile: MTCTile(.wind, 0))
    private let roundLabel = UILabel.mtc("", font: MTCTheme.title(34))
    private let dealerLabel = UILabel.mtc("", font: MTCTheme.body(15), color: MTCTheme.textSecondary)
    private let honbaLabel = UILabel.mtc("", font: MTCTheme.body(15), color: MTCTheme.textSecondary)

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Round Tracker"
        buildLayout()
        refresh()
    }

    private func buildLayout() {
        let stack = UIStackView()
        stack.axis = .vertical
        stack.spacing = 18
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        let inset = MTCTheme.screenInset
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 16),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: inset),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -inset)
        ])

        // Big status card.
        let card = MTCGlassCardView(goldBorder: true)
        bigTile.translatesAutoresizingMaskIntoConstraints = false
        let textStack = UIStackView(arrangedSubviews: [roundLabel, dealerLabel, honbaLabel])
        textStack.axis = .vertical
        textStack.spacing = 4
        textStack.translatesAutoresizingMaskIntoConstraints = false
        card.contentView.addSubview(bigTile)
        card.contentView.addSubview(textStack)
        NSLayoutConstraint.activate([
            bigTile.leadingAnchor.constraint(equalTo: card.contentView.leadingAnchor, constant: 20),
            bigTile.topAnchor.constraint(equalTo: card.contentView.topAnchor, constant: 20),
            bigTile.bottomAnchor.constraint(equalTo: card.contentView.bottomAnchor, constant: -20),
            bigTile.widthAnchor.constraint(equalToConstant: 64),
            bigTile.heightAnchor.constraint(equalToConstant: MTCTileRenderer.height(forWidth: 64)),
            textStack.leadingAnchor.constraint(equalTo: bigTile.trailingAnchor, constant: 18),
            textStack.centerYAnchor.constraint(equalTo: card.contentView.centerYAnchor),
            textStack.trailingAnchor.constraint(lessThanOrEqualTo: card.contentView.trailingAnchor, constant: -16)
        ])
        stack.addArrangedSubview(card)

        // Controls.
        stack.addArrangedSubview(MTCSectionHeader("Prevailing Wind"))
        stack.addArrangedSubview(makeStepperRow(
            minusSel: #selector(prevWind), plusSel: #selector(nextWind), tag: 0))

        stack.addArrangedSubview(MTCSectionHeader("Hand Number"))
        stack.addArrangedSubview(makeStepperRow(
            minusSel: #selector(prevHand), plusSel: #selector(nextHand), tag: 1))

        stack.addArrangedSubview(MTCSectionHeader("Dealer Seat"))
        let dealerSeg = UISegmentedControl(items: ["E", "S", "W", "N"])
        dealerSeg.selectedSegmentIndex = settings.dealerSeat
        dealerSeg.selectedSegmentTintColor = MTCTheme.gold
        dealerSeg.setTitleTextAttributes([.foregroundColor: MTCTheme.textSecondary], for: .normal)
        dealerSeg.setTitleTextAttributes([.foregroundColor: MTCTheme.tableGreenDark], for: .selected)
        dealerSeg.backgroundColor = MTCTheme.glassFillStrong
        dealerSeg.addTarget(self, action: #selector(dealerChanged(_:)), for: .valueChanged)
        stack.addArrangedSubview(dealerSeg)

        stack.addArrangedSubview(MTCSectionHeader("Honba Counter"))
        stack.addArrangedSubview(makeStepperRow(
            minusSel: #selector(minusHonba), plusSel: #selector(plusHonba), tag: 2))

        let reset = MTCPrimaryButton(title: "Reset to East 1")
        reset.addTarget(self, action: #selector(resetRound), for: .touchUpInside)
        stack.addArrangedSubview(reset)
    }

    private func makeStepperRow(minusSel: Selector, plusSel: Selector, tag: Int) -> UIView {
        let card = MTCGlassCardView()
        let minus = makeStepButton("minus", action: minusSel)
        let plus = makeStepButton("plus", action: plusSel)
        let value = UILabel.mtc("", font: MTCTheme.heading(20))
        value.textAlignment = .center
        value.tag = 100 + tag
        let row = UIStackView(arrangedSubviews: [minus, value, plus])
        row.axis = .horizontal
        row.distribution = .fillEqually
        row.translatesAutoresizingMaskIntoConstraints = false
        card.contentView.addSubview(row)
        NSLayoutConstraint.activate([
            row.topAnchor.constraint(equalTo: card.contentView.topAnchor, constant: 10),
            row.bottomAnchor.constraint(equalTo: card.contentView.bottomAnchor, constant: -10),
            row.leadingAnchor.constraint(equalTo: card.contentView.leadingAnchor, constant: 10),
            row.trailingAnchor.constraint(equalTo: card.contentView.trailingAnchor, constant: -10),
            card.heightAnchor.constraint(equalToConstant: 60)
        ])
        return card
    }

    private func makeStepButton(_ image: String, action: Selector) -> UIButton {
        let b = UIButton(type: .system)
        b.setImage(UIImage(systemName: image), for: .normal)
        b.tintColor = MTCTheme.gold
        b.addTarget(self, action: action, for: .touchUpInside)
        return b
    }

    // MARK: Refresh

    private func refresh() {
        let winds = ["East", "South", "West", "North"]
        let w = settings.roundWind
        bigTile.tile = MTCTile(.wind, w)
        roundLabel.text = "\(winds[safe: w] ?? "East") \(settings.roundNumber)"
        dealerLabel.text = "Dealer: \(winds[safe: settings.dealerSeat] ?? "East")"
        honbaLabel.text = "Honba: \(settings.honba)"

        (view.viewWithTag(100) as? UILabel)?.text = winds[safe: w] ?? "East"
        (view.viewWithTag(101) as? UILabel)?.text = "Hand \(settings.roundNumber)"
        (view.viewWithTag(102) as? UILabel)?.text = "\(settings.honba)"
    }

    // MARK: Actions

    @objc private func nextWind() {
        settings.roundWind = min(settings.includeWestRound ? 2 : 1, settings.roundWind + 1)
        refresh()
    }
    @objc private func prevWind() {
        settings.roundWind = max(0, settings.roundWind - 1)
        refresh()
    }
    @objc private func nextHand() {
        settings.roundNumber = min(4, settings.roundNumber + 1)
        refresh()
    }
    @objc private func prevHand() {
        settings.roundNumber = max(1, settings.roundNumber - 1)
        refresh()
    }
    @objc private func plusHonba() { settings.honba += 1; refresh() }
    @objc private func minusHonba() { settings.honba = max(0, settings.honba - 1); refresh() }

    @objc private func dealerChanged(_ sender: UISegmentedControl) {
        settings.dealerSeat = sender.selectedSegmentIndex
        refresh()
    }

    @objc private func resetRound() {
        settings.roundWind = 0
        settings.roundNumber = 1
        settings.honba = 0
        settings.dealerSeat = 0
        refresh()
    }
}
