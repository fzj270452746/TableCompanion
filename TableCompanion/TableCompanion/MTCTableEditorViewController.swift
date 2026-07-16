//
//  MTCTableEditorViewController.swift
//  MahjongTableCompanion
//
//  Create / edit a single table configuration template.
//

import UIKit

final class MTCTableEditorViewController: MTCBaseViewController {

    var onSave: (() -> Void)?

    private let existing: MTCTableSetup?
    private let scrollView = UIScrollView()
    private let stack = UIStackView()

    private let nameField = UITextField()
    private var clothIndex = 0
    private var seatIndex = 0
    private var windIndex = 0
    private var diceIndex = 0
    private let notesField = UITextView()

    private var clothButtons: [UIButton] = []
    private let seatControl = UISegmentedControl(items: ["E", "S", "W", "N"])
    private let windControl = UISegmentedControl(items: ["Standard", "Reversed"])
    private let diceControl = UISegmentedControl(items: ["Center", "Dealer", "Custom"])

    init(table: MTCTableSetup?) {
        self.existing = table
        if let t = table {
            clothIndex = t.clothColorIndex
            seatIndex = t.seatOrientation
            windIndex = t.windArrangement
            diceIndex = t.dicePosition
        }
        super.init(nibName: nil, bundle: nil)
    }
    required init?(coder: NSCoder) { fatalError() }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = existing == nil ? "New Table" : "Edit Table"
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .cancel, target: self, action: #selector(cancel))
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .save, target: self, action: #selector(saveTapped))
        buildForm()
    }

    private func buildForm() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        stack.axis = .vertical
        stack.spacing = 18
        stack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(stack)

        let inset = MTCTheme.screenInset
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            stack.topAnchor.constraint(equalTo: scrollView.contentLayoutGuide.topAnchor, constant: 18),
            stack.bottomAnchor.constraint(equalTo: scrollView.contentLayoutGuide.bottomAnchor, constant: -28),
            stack.leadingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.leadingAnchor, constant: inset),
            stack.trailingAnchor.constraint(equalTo: scrollView.frameLayoutGuide.trailingAnchor, constant: -inset)
        ])

        // Name
        stack.addArrangedSubview(MTCSectionHeader("Template Name"))
        nameField.text = existing?.name
        nameField.placeholder = "e.g. Friday Night Table"
        styleField(nameField)
        stack.addArrangedSubview(wrapInCard(nameField, height: 50))

        // Cloth color
        stack.addArrangedSubview(MTCSectionHeader("Cloth Color", tile: MTCTile(.dots, 6)))
        stack.addArrangedSubview(makeClothPicker())

        // Seat orientation
        stack.addArrangedSubview(MTCSectionHeader("Seat Facing Player", tile: MTCTile(.wind, 0)))
        seatControl.selectedSegmentIndex = seatIndex
        styleSegment(seatControl)
        stack.addArrangedSubview(seatControl)

        // Wind arrangement
        stack.addArrangedSubview(MTCSectionHeader("Wind Arrangement", tile: MTCTile(.wind, 2)))
        windControl.selectedSegmentIndex = windIndex
        styleSegment(windControl)
        stack.addArrangedSubview(windControl)

        // Dice position
        stack.addArrangedSubview(MTCSectionHeader("Dice Position"))
        diceControl.selectedSegmentIndex = diceIndex
        styleSegment(diceControl)
        stack.addArrangedSubview(diceControl)

        // Accessory notes
        stack.addArrangedSubview(MTCSectionHeader("Accessory Notes"))
        notesField.text = existing?.accessoryNotes
        notesField.backgroundColor = .clear
        notesField.textColor = MTCTheme.textPrimary
        notesField.font = MTCTheme.body(15)
        notesField.translatesAutoresizingMaskIntoConstraints = false
        stack.addArrangedSubview(wrapInCard(notesField, height: 100))
    }

    // MARK: Cloth picker

    private func makeClothPicker() -> UIView {
        let row = UIStackView()
        row.axis = .horizontal
        row.spacing = 10
        row.distribution = .fillEqually
        clothButtons = []
        for (i, entry) in MTCTheme.clothColors.enumerated() {
            let b = UIButton(type: .custom)
            b.backgroundColor = entry.color
            b.layer.cornerRadius = 10
            b.layer.borderWidth = (i == clothIndex) ? 3 : 1
            b.layer.borderColor = (i == clothIndex ? MTCTheme.gold : MTCTheme.glassStroke).cgColor
            b.tag = i
            b.addTarget(self, action: #selector(selectCloth(_:)), for: .touchUpInside)
            b.heightAnchor.constraint(equalToConstant: 44).isActive = true
            clothButtons.append(b)
            row.addArrangedSubview(b)
        }
        return row
    }

    @objc private func selectCloth(_ sender: UIButton) {
        clothIndex = sender.tag
        for (i, b) in clothButtons.enumerated() {
            b.layer.borderWidth = (i == clothIndex) ? 3 : 1
            b.layer.borderColor = (i == clothIndex ? MTCTheme.gold : MTCTheme.glassStroke).cgColor
        }
    }

    // MARK: Styling helpers

    private func styleField(_ field: UITextField) {
        field.textColor = MTCTheme.textPrimary
        field.font = MTCTheme.body(16)
        field.attributedPlaceholder = NSAttributedString(
            string: field.placeholder ?? "",
            attributes: [.foregroundColor: MTCTheme.textTertiary])
        field.translatesAutoresizingMaskIntoConstraints = false
    }

    private func styleSegment(_ control: UISegmentedControl) {
        control.selectedSegmentTintColor = MTCTheme.gold
        control.setTitleTextAttributes([.foregroundColor: MTCTheme.textSecondary], for: .normal)
        control.setTitleTextAttributes([.foregroundColor: MTCTheme.tableGreenDark], for: .selected)
        control.backgroundColor = MTCTheme.glassFillStrong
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

    // MARK: Actions

    @objc private func cancel() { dismiss(animated: true) }

    @objc private func saveTapped() {
        let name = (nameField.text ?? "").trimmingCharacters(in: .whitespaces)
        guard !name.isEmpty else {
            let alert = UIAlertController(title: "Name Required",
                                          message: "Please give this table a name.",
                                          preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
            return
        }
        var table = MTCTableSetup(
            id: existing?.id ?? UUID(),
            name: name,
            clothColorIndex: clothIndex,
            seatOrientation: seatControl.selectedSegmentIndex,
            windArrangement: windControl.selectedSegmentIndex,
            dicePosition: diceControl.selectedSegmentIndex,
            accessoryNotes: notesField.text,
            updatedAt: Date())
        if existing == nil {
            MTCDataService.shared.createTable(table)
        } else {
            MTCDataService.shared.updateTable(table)
        }
        _ = table
        onSave?()
        dismiss(animated: true)
    }
}
