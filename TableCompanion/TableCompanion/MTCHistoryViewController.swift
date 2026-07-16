//
//  MTCHistoryViewController.swift
//  MahjongTableCompanion
//
//  Session History: a searchable, filterable log of past activities with
//  date, location, players, rule set and notes.
//

import UIKit

final class MTCHistoryViewController: MTCBaseViewController {

    private var sessions: [MTCSession] = []
    private let tableView = UITableView(frame: .zero, style: .plain)
    private let searchController = UISearchController(searchResultsController: nil)
    private var emptyView: MTCEmptyStateView?

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "History"
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .add, target: self, action: #selector(addSession))
        setupSearch()
        setupTableView()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        reload()
    }

    private func setupSearch() {
        searchController.searchResultsUpdater = self
        searchController.obscuresBackgroundDuringPresentation = false
        searchController.searchBar.placeholder = "Search location, players, rules"
        searchController.searchBar.tintColor = MTCTheme.gold
        searchController.searchBar.searchTextField.textColor = MTCTheme.textPrimary
        navigationItem.searchController = searchController
        navigationItem.hidesSearchBarWhenScrolling = false
        definesPresentationContext = true
    }

    private func setupTableView() {
        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.backgroundColor = .clear
        tableView.separatorStyle = .none
        tableView.delegate = self
        tableView.dataSource = self
        tableView.contentInset = UIEdgeInsets(top: 8, left: 0, bottom: 24, right: 0)
        tableView.register(MTCSessionCell.self, forCellReuseIdentifier: "cell")
        view.addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
    }

    private func reload() {
        let query = searchController.searchBar.text
        sessions = MTCDataService.shared.fetchSessions(search: query)
        tableView.reloadData()
        let hasSearch = !(query ?? "").trimmingCharacters(in: .whitespaces).isEmpty
        if sessions.isEmpty {
            let msg = hasSearch ? "No sessions match your search."
                                : "No sessions logged yet.\nTap + after your next game."
            let ev = MTCEmptyStateView(message: msg)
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

    @objc private func addSession() {
        let editor = MTCSessionEditorViewController()
        editor.onSave = { [weak self] in self?.reload() }
        let nav = UINavigationController(rootViewController: editor)
        present(nav, animated: true)
    }
}

extension MTCHistoryViewController: UITableViewDataSource, UITableViewDelegate, UISearchResultsUpdating {

    func updateSearchResults(for searchController: UISearchController) {
        reload()
    }

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        sessions.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath) as! MTCSessionCell
        cell.configure(with: sessions[indexPath.row])
        return cell
    }

    func tableView(_ tableView: UITableView,
                   trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let delete = UIContextualAction(style: .destructive, title: "Delete") { [weak self] _, _, done in
            guard let self = self else { done(false); return }
            MTCDataService.shared.deleteSession(self.sessions[indexPath.row].id)
            self.reload()
            done(true)
        }
        return UISwipeActionsConfiguration(actions: [delete])
    }
}

// MARK: - Cell

final class MTCSessionCell: UITableViewCell {

    private let card = MTCGlassCardView()
    private let dateLabel = UILabel.mtc("", font: MTCTheme.heading(16))
    private let detailLabel = UILabel.mtc("", font: MTCTheme.body(13), color: MTCTheme.textSecondary, lines: 3)
    private let tileView = MTCTileView(tile: MTCTile(.characters, 1))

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
        tileView.translatesAutoresizingMaskIntoConstraints = false
        let textStack = UIStackView(arrangedSubviews: [dateLabel, detailLabel])
        textStack.axis = .vertical
        textStack.spacing = 4
        textStack.translatesAutoresizingMaskIntoConstraints = false
        card.contentView.addSubview(textStack)
        card.contentView.addSubview(tileView)
        NSLayoutConstraint.activate([
            card.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            card.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),
            card.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: MTCTheme.screenInset),
            card.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -MTCTheme.screenInset),

            tileView.trailingAnchor.constraint(equalTo: card.contentView.trailingAnchor, constant: -14),
            tileView.topAnchor.constraint(equalTo: card.contentView.topAnchor, constant: 14),
            tileView.widthAnchor.constraint(equalToConstant: 30),
            tileView.heightAnchor.constraint(equalToConstant: MTCTileRenderer.height(forWidth: 30)),

            textStack.topAnchor.constraint(equalTo: card.contentView.topAnchor, constant: 14),
            textStack.bottomAnchor.constraint(equalTo: card.contentView.bottomAnchor, constant: -14),
            textStack.leadingAnchor.constraint(equalTo: card.contentView.leadingAnchor, constant: 14),
            textStack.trailingAnchor.constraint(equalTo: tileView.leadingAnchor, constant: -10)
        ])
    }

    func configure(with session: MTCSession) {
        let fmt = DateFormatter()
        fmt.dateStyle = .medium
        fmt.timeStyle = .short
        dateLabel.text = fmt.string(from: session.date)
        var parts: [String] = []
        if let loc = session.location, !loc.isEmpty { parts.append("📍 \(loc)") }
        if let players = session.playerNames, !players.isEmpty { parts.append("👥 \(players)") }
        if let rules = session.ruleSet, !rules.isEmpty { parts.append("📖 \(rules)") }
        if let table = session.tableName, !table.isEmpty { parts.append("🀄 \(table)") }
        if let notes = session.notes, !notes.isEmpty { parts.append(notes) }
        detailLabel.text = parts.joined(separator: "\n")
    }
}
