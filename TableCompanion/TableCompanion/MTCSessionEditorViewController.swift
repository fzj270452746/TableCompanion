//
//  MTCSessionEditorViewController.swift
//  MahjongTableCompanion
//
//  Log a completed session: date, location, players, rule set, table & notes.
//

import UIKit

final class MTCSessionEditorViewController: MTCBaseViewController {

    var onSave: (() -> Void)?

    private let stack = UIStackView()
    private let datePicker = UIDatePicker()
    private let locationField = UITextField()
    private let playersField = UITextField()
    private let rulesField = UITextField()
    private let tableField = UITextField()
    private let notesField = UITextView()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Log Session"
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .cancel, target: self, action: #selector(cancel))
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .save, target: self, action: #selector(saveTapped))
        buildForm()
    }

    private func buildForm() {
        let scroll = UIScrollView()
        scroll.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scroll)
        stack.axis = .vertical
        stack.spacing = 16
        stack.translatesAutoresizingMaskIntoConstraints = false
        scroll.addSubview(stack)
        let inset = MTCTheme.screenInset
        NSLayoutConstraint.activate([
            scroll.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            scroll.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            scroll.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scroll.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            stack.topAnchor.constraint(equalTo: scroll.contentLayoutGuide.topAnchor, constant: 18),
            stack.bottomAnchor.constraint(equalTo: scroll.contentLayoutGuide.bottomAnchor, constant: -28),
            stack.leadingAnchor.constraint(equalTo: scroll.frameLayoutGuide.leadingAnchor, constant: inset),
            stack.trailingAnchor.constraint(equalTo: scroll.frameLayoutGuide.trailingAnchor, constant: -inset)
        ])

        stack.addArrangedSubview(MTCSectionHeader("Date & Time", tile: MTCTile(.wind, 0)))
        datePicker.datePickerMode = .dateAndTime
        datePicker.preferredDatePickerStyle = .compact
        datePicker.tintColor = MTCTheme.gold
        datePicker.overrideUserInterfaceStyle = .dark
        stack.addArrangedSubview(wrapInCard(datePicker, height: 50))

        stack.addArrangedSubview(MTCSectionHeader("Location"))
        stack.addArrangedSubview(field(locationField, placeholder: "e.g. Home"))

        stack.addArrangedSubview(MTCSectionHeader("Players"))
        stack.addArrangedSubview(field(playersField, placeholder: "Comma-separated names"))

        stack.addArrangedSubview(MTCSectionHeader("Rule Set"))
        stack.addArrangedSubview(field(rulesField, placeholder: "e.g. Riichi, Cantonese"))

        stack.addArrangedSubview(MTCSectionHeader("Table"))
        let lastTable = MTCSettings.shared.lastTableName ?? MTCDataService.shared.fetchTables().first?.name
        tableField.text = lastTable
        stack.addArrangedSubview(field(tableField, placeholder: "Table template name"))

        stack.addArrangedSubview(MTCSectionHeader("Notes"))
        notesField.backgroundColor = .clear
        notesField.textColor = MTCTheme.textPrimary
        notesField.font = MTCTheme.body(15)
        notesField.translatesAutoresizingMaskIntoConstraints = false
        stack.addArrangedSubview(wrapInCard(notesField, height: 90))
    }

    private func field(_ tf: UITextField, placeholder: String) -> UIView {
        tf.textColor = MTCTheme.textPrimary
        tf.font = MTCTheme.body(16)
        tf.attributedPlaceholder = NSAttributedString(
            string: placeholder,
            attributes: [.foregroundColor: MTCTheme.textTertiary])
        tf.translatesAutoresizingMaskIntoConstraints = false
        return wrapInCard(tf, height: 50)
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
        let session = MTCSession(
            id: UUID(),
            date: datePicker.date,
            location: locationField.text,
            playerNames: playersField.text,
            ruleSet: rulesField.text,
            notes: notesField.text,
            tableName: tableField.text)
        MTCDataService.shared.createSession(session)
        if let t = tableField.text, !t.isEmpty { MTCSettings.shared.lastTableName = t }
        onSave?()
        dismiss(animated: true)
    }
}
