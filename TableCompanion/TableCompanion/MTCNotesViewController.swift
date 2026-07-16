//
//  MTCNotesViewController.swift
//  MahjongTableCompanion
//
//  Table Notes: quick capture of special rules, temporary agreements and
//  match notes. Notes can be pinned to the dashboard.
//

import UIKit

final class MTCNotesViewController: MTCBaseViewController {

    private var notes: [MTCNote] = []
    private let tableView = UITableView(frame: .zero, style: .plain)
    private var emptyView: MTCEmptyStateView?

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Table Notes"
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .add, target: self, action: #selector(addNote))
        setupTableView()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reload()
    }

    private func setupTableView() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.delegate = self
        tableView.dataSource = self
        tableView.contentInset = UIEdgeInsets(top: 8, left: 0, bottom: 24, right: 0)
        tableView.register(MTCNoteCell.self, forCellReuseIdentifier: "cell")
        view.addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
    }

    private func reload() {
        notes = MTCDataService.shared.fetchNotes()
        tableView.reloadData()
        if notes.isEmpty {
            let ev = MTCEmptyStateView(message: "No notes yet.\nTap + to record a rule or agreement.")
            ev.translatesAutoresizingMaskIntoConstraints = false
            view.addSubview(ev)
            NSLayoutConstraint.activate([
                ev.centerXAnchor.constraint(equalTo: view.centerXAnchor),
                ev.centerYAnchor.constraint(equalTo: view.centerYAnchor),
                ev.leadingAnchor.constraint(equalTo: view.leadingAnchor),
                ev.trailingAnchor.constraint(equalTo: view.trailingAnchor)
            ])
            emptyView = ev
        } else {
            emptyView?.removeFromSuperview()
            emptyView = nil
        }
    }

    @objc private func addNote() {
        let alert = UIAlertController(title: "New Note", message: nil, preferredStyle: .alert)
        alert.addTextField { tf in tf.placeholder = "Note text" }

        let categories = ["Rule", "Agreement", "Match"]
        // Present category choice via action sheet after text entry.
        let addAction = UIAlertAction(title: "Next", style: .default) { [weak self, weak alert] _ in
            guard let self = self,
                  let text = alert?.textFields?.first?.text,
                  !text.trimmingCharacters(in: .whitespaces).isEmpty else { return }
            let sheet = UIAlertController(title: "Category", message: nil, preferredStyle: .actionSheet)
            for (i, name) in categories.enumerated() {
                sheet.addAction(UIAlertAction(title: name, style: .default) { _ in
                    MTCDataService.shared.createNote(text: text, category: i)
                    self.reload()
                })
            }
            sheet.addAction(UIAlertAction(title: "Cancel", style: .cancel))
            if let pop = sheet.popoverPresentationController {
                pop.sourceView = self.view
                pop.sourceRect = CGRect(x: self.view.bounds.midX, y: self.view.bounds.midY, width: 0, height: 0)
            }
            self.present(sheet, animated: true)
        }
        alert.addAction(addAction)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        present(alert, animated: true)
    }
}

extension MTCNotesViewController: UITableViewDataSource, UITableViewDelegate {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        notes.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath) as! MTCNoteCell
        cell.configure(with: notes[indexPath.row])
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        MTCDataService.shared.togglePin(notes[indexPath.row].id)
        reload()
    }

    func tableView(_ tableView: UITableView,
                   trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let delete = UIContextualAction(style: .destructive, title: "Delete") { [weak self] _, _, done in
            guard let self = self else { done(false); return }
            MTCDataService.shared.deleteNote(self.notes[indexPath.row].id)
            self.reload()
            done(true)
        }
        let note = notes[indexPath.row]
        let pin = UIContextualAction(style: .normal, title: note.pinned ? "Unpin" : "Pin") { [weak self] _, _, done in
            guard let self = self else { done(false); return }
            MTCDataService.shared.togglePin(note.id)
            self.reload()
            done(true)
        }
        pin.backgroundColor = MTCTheme.goldDeep
        return UISwipeActionsConfiguration(actions: [delete, pin])
    }
}

// MARK: - Cell

final class MTCNoteCell: UITableViewCell {

    private let card = MTCGlassCardView()
    private let tagLabel = UILabel.mtc("", font: MTCTheme.heading(11), color: MTCTheme.gold)
    private let textView = UILabel.mtc("", font: MTCTheme.body(15), lines: 0)
    private let pinIcon = UIImageView()

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        backgroundColor = .clear
        selectionStyle = .none
        setup()
    }
    required init?(coder: NSCoder) { fatalError() }

    private func setup() {
        card.translatesAutoresizingMaskIntoConstraints = false
        contentView.addSubview(card)
        pinIcon.tintColor = MTCTheme.gold
        pinIcon.translatesAutoresizingMaskIntoConstraints = false
        let textStack = UIStackView(arrangedSubviews: [tagLabel, textView])
        textStack.axis = .vertical
        textStack.spacing = 4
        textStack.translatesAutoresizingMaskIntoConstraints = false
        card.contentView.addSubview(textStack)
        card.contentView.addSubview(pinIcon)
        NSLayoutConstraint.activate([
            card.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            card.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),
            card.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: MTCTheme.screenInset),
            card.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -MTCTheme.screenInset),

            pinIcon.topAnchor.constraint(equalTo: card.contentView.topAnchor, constant: 14),
            pinIcon.trailingAnchor.constraint(equalTo: card.contentView.trailingAnchor, constant: -14),
            pinIcon.widthAnchor.constraint(equalToConstant: 16),
            pinIcon.heightAnchor.constraint(equalToConstant: 16),

            textStack.topAnchor.constraint(equalTo: card.contentView.topAnchor, constant: 14),
            textStack.bottomAnchor.constraint(equalTo: card.contentView.bottomAnchor, constant: -14),
            textStack.leadingAnchor.constraint(equalTo: card.contentView.leadingAnchor, constant: 14),
            textStack.trailingAnchor.constraint(equalTo: pinIcon.leadingAnchor, constant: -10)
        ])
    }

    func configure(with note: MTCNote) {
        let categories = ["Rule", "Agreement", "Match"]
        tagLabel.text = (categories[safe: note.category] ?? "Note").uppercased()
        textView.text = note.text
        pinIcon.image = UIImage(systemName: note.pinned ? "pin.fill" : "pin")
        pinIcon.alpha = note.pinned ? 1.0 : 0.35
    }
}
