//
//  MTCTablesViewController.swift
//  MahjongTableCompanion
//
//  Table Setup: list of saved table configuration templates with create /
//  edit / delete. Each template stores cloth color, seat orientation, wind
//  arrangement, dice position and accessory notes.
//

import UIKit

final class MTCTablesViewController: MTCBaseViewController {

    private var tables: [MTCTableSetup] = []
    private let tableView = UITableView(frame: .zero, style: .plain)
    private var emptyView: MTCEmptyStateView?

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Tables"
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .add, target: self, action: #selector(addTable))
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
        tableView.register(MTCTableCell.self, forCellReuseIdentifier: "cell")
        view.addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
    }

    private func reload() {
        tables = MTCDataService.shared.fetchTables()
        tableView.reloadData()
        updateEmptyState()
    }

    private func updateEmptyState() {
        if tables.isEmpty {
            let ev = MTCEmptyStateView(message: "No table templates yet.\nTap + to build your first table.")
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

    @objc private func addTable() {
        let editor = MTCTableEditorViewController(table: nil)
        editor.onSave = { [weak self] in self?.reload() }
        let nav = UINavigationController(rootViewController: editor)
        present(nav, animated: true)
    }
}

extension MTCTablesViewController: UITableViewDataSource, UITableViewDelegate {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        tables.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath) as! MTCTableCell
        cell.configure(with: tables[indexPath.row])
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let editor = MTCTableEditorViewController(table: tables[indexPath.row])
        editor.onSave = { [weak self] in self?.reload() }
        let nav = UINavigationController(rootViewController: editor)
        present(nav, animated: true)
    }

    func tableView(_ tableView: UITableView,
                   trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let delete = UIContextualAction(style: .destructive, title: "Delete") { [weak self] _, _, done in
            guard let self = self else { done(false); return }
            MTCDataService.shared.deleteTable(self.tables[indexPath.row].id)
            self.reload()
            done(true)
        }
        return UISwipeActionsConfiguration(actions: [delete])
    }
}

// MARK: - Cell

final class MTCTableCell: UITableViewCell {

    private let card = MTCGlassCardView()
    private let swatch = UIView()
    private let nameLabel = UILabel.mtc("", font: MTCTheme.heading(17))
    private let detailLabel = UILabel.mtc("", font: MTCTheme.body(13), color: MTCTheme.textSecondary, lines: 2)
    private let tileView = MTCTileView(tile: MTCTile(.dots, 5))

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

        swatch.translatesAutoresizingMaskIntoConstraints = false
        swatch.layer.cornerRadius = 8
        swatch.layer.borderWidth = 1
        swatch.layer.borderColor = MTCTheme.glassStroke.cgColor

        tileView.translatesAutoresizingMaskIntoConstraints = false

        let textStack = UIStackView(arrangedSubviews: [nameLabel, detailLabel])
        textStack.axis = .vertical
        textStack.spacing = 4
        textStack.translatesAutoresizingMaskIntoConstraints = false

        card.contentView.addSubview(swatch)
        card.contentView.addSubview(textStack)
        card.contentView.addSubview(tileView)

        NSLayoutConstraint.activate([
            card.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            card.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),
            card.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: MTCTheme.screenInset),
            card.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -MTCTheme.screenInset),

            swatch.leadingAnchor.constraint(equalTo: card.contentView.leadingAnchor, constant: 14),
            swatch.centerYAnchor.constraint(equalTo: card.contentView.centerYAnchor),
            swatch.widthAnchor.constraint(equalToConstant: 46),
            swatch.heightAnchor.constraint(equalToConstant: 46),

            textStack.leadingAnchor.constraint(equalTo: swatch.trailingAnchor, constant: 14),
            textStack.topAnchor.constraint(equalTo: card.contentView.topAnchor, constant: 16),
            textStack.bottomAnchor.constraint(equalTo: card.contentView.bottomAnchor, constant: -16),
            textStack.trailingAnchor.constraint(equalTo: tileView.leadingAnchor, constant: -10),

            tileView.trailingAnchor.constraint(equalTo: card.contentView.trailingAnchor, constant: -14),
            tileView.centerYAnchor.constraint(equalTo: card.contentView.centerYAnchor),
            tileView.widthAnchor.constraint(equalToConstant: 34),
            tileView.heightAnchor.constraint(equalToConstant: MTCTileRenderer.height(forWidth: 34))
        ])
    }

    func configure(with table: MTCTableSetup) {
        nameLabel.text = table.name
        swatch.backgroundColor = MTCTheme.clothColor(table.clothColorIndex)
        let orientations = ["East seat front", "South seat front", "West seat front", "North seat front"]
        let dice = ["Dice center", "Dice at dealer", "Dice custom"]
        let cloth = MTCTheme.clothColors[safe: table.clothColorIndex]?.name ?? "Custom"
        var detail = "\(cloth) cloth · \(orientations[safe: table.seatOrientation] ?? "") · \(dice[safe: table.dicePosition] ?? "")"
        if let notes = table.accessoryNotes, !notes.isEmpty {
            detail += "\n\(notes)"
        }
        detailLabel.text = detail
    }
}
