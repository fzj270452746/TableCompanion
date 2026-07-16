//
//  MTCPlayerEditorViewController.swift
//  MahjongTableCompanion
//
//  Create / edit a single player: nickname, avatar color, preferred seat.
//

import UIKit

final class MTCPlayerEditorViewController: MTCBaseViewController {

    var onSave: (() -> Void)?

    private let existing: MTCPlayer?
    private let stack = UIStackView()

    private let nameField = UITextField()
    private var colorIndex = 0
    private var colorButtons: [UIButton] = []
    private let seatControl = UISegmentedControl(items: ["Any", "E", "S", "W", "N"])

    init(player: MTCPlayer?) {
        self.existing = player
        self.colorIndex = player?.colorIndex ?? 0
        super.init(nibName: nil, bundle: nil)
    }
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = existing == nil ? "New Player" : "Edit Player"
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .cancel, target: self, action: #selector(cancel))
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .save, target: self, action: #selector(saveTapped))
        buildForm()
    }

    private func buildForm() {
        stack.axis = .vertical
        stack.spacing = 18
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        let inset = MTCTheme.screenInset
        NSLayoutConstraint.activate([
            stack.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 18),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: inset),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -inset)
        ])

        stack.addArrangedSubview(MTCSectionHeader("Nickname"))
        nameField.text = existing?.name
        nameField.placeholder = "e.g. Akira"
        nameField.textColor = MTCTheme.textPrimary
        nameField.font = MTCTheme.body(16)
        nameField.attributedPlaceholder = NSAttributedString(
            string: "e.g. Akira",
            attributes: [.foregroundColor: MTCTheme.textTertiary])
        nameField.translatesAutoresizingMaskIntoConstraints = false
        stack.addArrangedSubview(wrapInCard(nameField, height: 50))

        stack.addArrangedSubview(MTCSectionHeader("Avatar Color", tile: MTCTile(.dragon, 0)))
        stack.addArrangedSubview(makeColorPicker())

        stack.addArrangedSubview(MTCSectionHeader("Preferred Seat", tile: MTCTile(.wind, 0)))
        seatControl.selectedSegmentIndex = (existing?.preferredSeat ?? -1) + 1
        seatControl.selectedSegmentTintColor = MTCTheme.gold
        seatControl.setTitleTextAttributes([.foregroundColor: MTCTheme.textSecondary], for: .normal)
        seatControl.setTitleTextAttributes([.foregroundColor: MTCTheme.tableGreenDark], for: .selected)
        seatControl.backgroundColor = MTCTheme.glassFillStrong
        stack.addArrangedSubview(seatControl)
    }

    private func makeColorPicker() -> UIView {
        let row = UIStackView()
        row.axis = .horizontal
        row.spacing = 10
        row.distribution = .fillEqually
        colorButtons = []
        for (i, color) in MTCTheme.avatarColors.enumerated() {
            let b = UIButton(type: .custom)
            b.backgroundColor = color
            b.layer.cornerRadius = 20
            b.layer.borderWidth = (i == colorIndex) ? 3 : 1
            b.layer.borderColor = (i == colorIndex ? MTCTheme.gold : MTCTheme.glassStroke).cgColor
            b.tag = i
            b.addTarget(self, action: #selector(selectColor(_:)), for: .touchUpInside)
            b.heightAnchor.constraint(equalToConstant: 40).isActive = true
            colorButtons.append(b)
            row.addArrangedSubview(b)
        }
        return row
    }

    @objc private func selectColor(_ sender: UIButton) {
        colorIndex = sender.tag
        for (i, b) in colorButtons.enumerated() {
            b.layer.borderWidth = (i == colorIndex) ? 3 : 1
            b.layer.borderColor = (i == colorIndex ? MTCTheme.gold : MTCTheme.glassStroke).cgColor
        }
    }

    private func wrapInCard(_ content: UIView, height: CGFloat) -> UIView {
        let card = MTCGlassCardView()
        content.translatesAutoresizingMaskIntoConstraints = false
        card.contentView.addSubview(content)
        NSLayoutConstraint.activate([
            content.topAnchor.constraint(equalTo: card.contentView.topAnchor, constant: 8),
            content.bottomAnchor.constraint(equalTo: card.contentView.bottomAnchor, constant: -8),
            content.leadingAnchor.constraint(equalTo: card.contentView.leadingAnchor, constant: 14),
            content.trailingAnchor.constraint(equalTo: card.contentView.trailingAnchor, constant: -14),
            card.heightAnchor.constraint(greaterThanOrEqualToConstant: height)
        ])
        return card
    }

    @objc private func cancel() { dismiss(animated: true) }

    @objc private func saveTapped() {
        let name = (nameField.text ?? "").trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty else {
            let alert = UIAlertController(title: "Name Required",
                                          message: "Please enter a nickname.",
                                          preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
            return
        }
        let seat = seatControl.selectedSegmentIndex - 1
        if var player = existing {
            player.name = name
            player.colorIndex = colorIndex
            player.preferredSeat = seat
            MTCDataService.shared.updatePlayer(player)
        } else {
            MTCDataService.shared.createPlayer(name: name, colorIndex: colorIndex, preferredSeat: seat)
        }
        onSave?()
        dismiss(animated: true)
    }
}
