//
//  MTCPlayersViewController.swift
//  MahjongTableCompanion
//
//  Seat Manager: fixed roster of playing partners with nickname, avatar
//  color, preferred seat, favorite flag and a one-tap random seat draw.
//

import UIKit

final class MTCPlayersViewController: MTCBaseViewController {

    private var players: [MTCPlayer] = []
    private let tableView = UITableView(frame: .zero, style: .plain)
    private var emptyView: MTCEmptyStateView?

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Players"
        navigationItem.rightBarButtonItem = UIBarButtonItem(
            barButtonSystemItem: .add, target: self, action: #selector(addPlayer))
        navigationItem.leftBarButtonItem = UIBarButtonItem(
            image: UIImage(systemName: "shuffle"), style: .plain,
            target: self, action: #selector(randomSeats))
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
        tableView.register(MTCPlayerCell.self, forCellReuseIdentifier: "cell")
        view.addSubview(tableView)
        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor)
        ])
    }

    private func reload() {
        players = MTCDataService.shared.fetchPlayers()
        tableView.reloadData()
        updateEmptyState()
    }

    private func updateEmptyState() {
        if players.isEmpty {
            let ev = MTCEmptyStateView(message: "No players yet.\nTap + to add your regular partners.")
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

    @objc private func addPlayer() {
        presentEditor(for: nil)
    }

    private func presentEditor(for player: MTCPlayer?) {
        let editor = MTCPlayerEditorViewController(player: player)
        editor.onSave = { [weak self] in self?.reload() }
        let nav = UINavigationController(rootViewController: editor)
        present(nav, animated: true)
    }

    @objc private func randomSeats() {
        let roster = players
        guard roster.count >= 2 else {
            let alert = UIAlertController(title: "Need More Players",
                                          message: "Add at least two players to draw seats.",
                                          preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .default))
            present(alert, animated: true)
            return
        }
        // Take up to four players and shuffle them into E/S/W/N.
        let chosen = Array(roster.shuffled().prefix(4))
        let winds = ["East", "South", "West", "North"]
        let lines = chosen.enumerated().map { "\(winds[$0.offset]) — \($0.element.name)" }
        let alert = UIAlertController(title: "Random Seats",
                                      message: lines.joined(separator: "\n"),
                                      preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Draw Again", style: .default) { [weak self] _ in
            self?.randomSeats()
        })
        alert.addAction(UIAlertAction(title: "Done", style: .cancel))
        present(alert, animated: true)
    }
}

extension MTCPlayersViewController: UITableViewDataSource, UITableViewDelegate {

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        players.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "cell", for: indexPath) as! MTCPlayerCell
        cell.configure(with: players[indexPath.row])
        cell.onStarTapped = { [weak self] in
            guard let self = self else { return }
            MTCDataService.shared.toggleFavorite(self.players[indexPath.row].id)
            self.reload()
        }
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        presentEditor(for: players[indexPath.row])
    }

    func tableView(_ tableView: UITableView,
                   trailingSwipeActionsConfigurationForRowAt indexPath: IndexPath) -> UISwipeActionsConfiguration? {
        let delete = UIContextualAction(style: .destructive, title: "Delete") { [weak self] _, _, done in
            guard let self = self else { done(false); return }
            MTCDataService.shared.deletePlayer(self.players[indexPath.row].id)
            self.reload()
            done(true)
        }
        return UISwipeActionsConfiguration(actions: [delete])
    }
}

// MARK: - Cell

final class MTCPlayerCell: UITableViewCell {

    var onStarTapped: (() -> Void)?

    private let card = MTCGlassCardView()
    private let avatar = MTCAvatarView(initials: "?", colorIndex: 0, diameter: 46)
    private let nameLabel = UILabel.mtc("", font: MTCTheme.heading(17))
    private let detailLabel = UILabel.mtc("", font: MTCTheme.body(13), color: MTCTheme.textSecondary)
    private let starButton = UIButton(type: .system)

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

        let textStack = UIStackView(arrangedSubviews: [nameLabel, detailLabel])
        textStack.axis = .vertical
        textStack.spacing = 3
        textStack.translatesAutoresizingMaskIntoConstraints = false

        starButton.tintColor = MTCTheme.gold
        starButton.translatesAutoresizingMaskIntoConstraints = false
        starButton.addTarget(self, action: #selector(starTapped), for: .touchUpInside)

        card.contentView.addSubview(avatar)
        card.contentView.addSubview(textStack)
        card.contentView.addSubview(starButton)

        NSLayoutConstraint.activate([
            card.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 6),
            card.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -6),
            card.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: MTCTheme.screenInset),
            card.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -MTCTheme.screenInset),

            avatar.leadingAnchor.constraint(equalTo: card.contentView.leadingAnchor, constant: 14),
            avatar.centerYAnchor.constraint(equalTo: card.contentView.centerYAnchor),

            textStack.leadingAnchor.constraint(equalTo: avatar.trailingAnchor, constant: 14),
            textStack.topAnchor.constraint(equalTo: card.contentView.topAnchor, constant: 16),
            textStack.bottomAnchor.constraint(equalTo: card.contentView.bottomAnchor, constant: -16),
            textStack.trailingAnchor.constraint(equalTo: starButton.leadingAnchor, constant: -10),

            starButton.trailingAnchor.constraint(equalTo: card.contentView.trailingAnchor, constant: -14),
            starButton.centerYAnchor.constraint(equalTo: card.contentView.centerYAnchor),
            starButton.widthAnchor.constraint(equalToConstant: 34),
            starButton.heightAnchor.constraint(equalToConstant: 34)
        ])
    }

    func configure(with player: MTCPlayer) {
        avatar.update(initials: player.name.mtcInitials, colorIndex: player.colorIndex)
        nameLabel.text = player.name
        let seats = ["East", "South", "West", "North"]
        var detail = "Seat: " + (player.preferredSeat >= 0 ? (seats[safe: player.preferredSeat] ?? "Any") : "Any")
        if let last = player.lastPlayed {
            let fmt = DateFormatter()
            fmt.dateStyle = .medium
            detail += " · Last: \(fmt.string(from: last))"
        }
        detailLabel.text = detail
        let star = player.favorite ? "star.fill" : "star"
        starButton.setImage(UIImage(systemName: star), for: .normal)
    }

    @objc private func starTapped() { onStarTapped?() }
}
