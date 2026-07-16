//
//  MTCToolViewControllers.swift
//  MahjongTableCompanion
//
//  The four standalone quick utilities: Dice Roller, Wind Indicator, Timer,
//  and Random First Dealer. Each is fully self-contained.
//

import UIKit

// MARK: - Dice Roller

final class MTCDiceRollerViewController: MTCBaseViewController {

    private let die1 = MTCDieView()
    private let die2 = MTCDieView()
    private let totalLabel = UILabel.mtc("Tap Roll", font: MTCTheme.heading(18), color: MTCTheme.textSecondary)

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Dice Roller"

        let diceRow = UIStackView(arrangedSubviews: [die1, die2])
        diceRow.axis = .horizontal
        diceRow.spacing = 20
        diceRow.distribution = .fillEqually
        diceRow.translatesAutoresizingMaskIntoConstraints = false

        let rollButton = MTCPrimaryButton(title: "Roll Dice")
        rollButton.addTarget(self, action: #selector(roll), for: .touchUpInside)
        rollButton.translatesAutoresizingMaskIntoConstraints = false

        let stack = UIStackView(arrangedSubviews: [diceRow, totalLabel, rollButton])
        stack.axis = .vertical
        stack.spacing = 28
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
        totalLabel.textAlignment = .center
        view.addSubview(stack)

        NSLayoutConstraint.activate([
            stack.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            die1.widthAnchor.constraint(equalToConstant: 90),
            die1.heightAnchor.constraint(equalToConstant: 90),
            die2.widthAnchor.constraint(equalToConstant: 90),
            die2.heightAnchor.constraint(equalToConstant: 90),
            rollButton.widthAnchor.constraint(equalTo: stack.widthAnchor)
        ])
        roll()
    }

    @objc private func roll() {
        let v1 = Int.random(in: 1...6)
        let v2 = Int.random(in: 1...6)
        UIView.transition(with: die1, duration: 0.25, options: .transitionFlipFromLeft) {
            self.die1.value = v1
        }
        UIView.transition(with: die2, duration: 0.25, options: .transitionFlipFromRight) {
            self.die2.value = v2
        }
        totalLabel.text = "Total: \(v1 + v2)"
        totalLabel.textColor = MTCTheme.gold
    }
}

/// A single pip-face die drawn with Core Graphics.
final class MTCDieView: UIView {
    var value: Int = 1 { didSet { setNeedsDisplay() } }

    override init(frame: CGRect) {
        super.init(frame: frame)
        backgroundColor = .clear
        isOpaque = false
    }
    required init?(coder: NSCoder) { super.init(coder: coder); backgroundColor = .clear }

    override func draw(_ rect: CGRect) {
        let body = rect.insetBy(dx: 4, dy: 4)
        let path = UIBezierPath(roundedRect: body, cornerRadius: body.width * 0.22)
        UIColor(white: 0.98, alpha: 1).setFill()
        path.fill()
        MTCTheme.goldDeep.withAlphaComponent(0.4).setStroke()
        path.lineWidth = 1.5
        path.stroke()

        let pip = body.width * 0.16
        let color = MTCTheme.tableGreenDark
        color.setFill()

        func dot(_ cx: CGFloat, _ cy: CGFloat) {
            let r = CGRect(x: body.minX + cx * body.width - pip / 2,
                           y: body.minY + cy * body.height - pip / 2,
                           width: pip, height: pip)
            UIBezierPath(ovalIn: r).fill()
        }

        let l: CGFloat = 0.26, m: CGFloat = 0.5, h: CGFloat = 0.74
        switch value {
        case 1: dot(m, m)
        case 2: dot(l, l); dot(h, h)
        case 3: dot(l, l); dot(m, m); dot(h, h)
        case 4: dot(l, l); dot(h, l); dot(l, h); dot(h, h)
        case 5: dot(l, l); dot(h, l); dot(m, m); dot(l, h); dot(h, h)
        default: dot(l, l); dot(h, l); dot(l, m); dot(h, m); dot(l, h); dot(h, h)
        }
    }
}

// MARK: - Wind Indicator

final class MTCWindIndicatorViewController: MTCBaseViewController {

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Wind Indicator"

        let labels = ["East", "South", "West", "North"]
        let grid = UIStackView()
        grid.axis = .vertical
        grid.spacing = 16
        grid.translatesAutoresizingMaskIntoConstraints = false

        for pair in [(0, 1), (2, 3)] {
            let row = UIStackView()
            row.axis = .horizontal
            row.spacing = 16
            row.distribution = .fillEqually
            for idx in [pair.0, pair.1] {
                row.addArrangedSubview(makeWindCard(tile: MTCTile(.wind, idx), name: labels[idx]))
            }
            grid.addArrangedSubview(row)
        }

        view.addSubview(grid)
        NSLayoutConstraint.activate([
            grid.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            grid.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: MTCTheme.screenInset),
            grid.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -MTCTheme.screenInset)
        ])
    }

    private func makeWindCard(tile: MTCTile, name: String) -> UIView {
        let card = MTCGlassCardView()
        let tileView = MTCTileView(tile: tile)
        tileView.translatesAutoresizingMaskIntoConstraints = false
        let label = UILabel.mtc(name, font: MTCTheme.heading(16))
        label.textAlignment = .center
        let stack = UIStackView(arrangedSubviews: [tileView, label])
        stack.axis = .vertical
        stack.spacing = 10
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
        card.contentView.addSubview(stack)
        NSLayoutConstraint.activate([
            tileView.widthAnchor.constraint(equalToConstant: 56),
            tileView.heightAnchor.constraint(equalToConstant: MTCTileRenderer.height(forWidth: 56)),
            stack.topAnchor.constraint(equalTo: card.contentView.topAnchor, constant: 18),
            stack.bottomAnchor.constraint(equalTo: card.contentView.bottomAnchor, constant: -18),
            stack.centerXAnchor.constraint(equalTo: card.contentView.centerXAnchor)
        ])
        return card
    }
}

// MARK: - Timer

final class MTCTimerViewController: MTCBaseViewController {

    private var remaining: Int = 300
    private var timer: Timer?
    private let timeLabel = UILabel.mtc("05:00", font: MTCTheme.mono(64, weight: .bold))
    private let startButton = MTCPrimaryButton(title: "Start")

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Timer"

        timeLabel.textAlignment = .center

        let presets = UISegmentedControl(items: ["3m", "5m", "8m", "10m"])
        presets.selectedSegmentIndex = 1
        presets.selectedSegmentTintColor = MTCTheme.gold
        presets.setTitleTextAttributes([.foregroundColor: MTCTheme.textSecondary], for: .normal)
        presets.setTitleTextAttributes([.foregroundColor: MTCTheme.tableGreenDark], for: .selected)
        presets.backgroundColor = MTCTheme.glassFillStrong
        presets.addTarget(self, action: #selector(presetChanged(_:)), for: .valueChanged)

        startButton.addTarget(self, action: #selector(toggle), for: .touchUpInside)
        let resetButton = MTCPrimaryButton(title: "Reset")
        resetButton.backgroundColor = MTCTheme.glassFillStrong
        resetButton.setTitleColor(MTCTheme.textPrimary, for: .normal)
        resetButton.addTarget(self, action: #selector(reset), for: .touchUpInside)

        let buttonRow = UIStackView(arrangedSubviews: [startButton, resetButton])
        buttonRow.axis = .horizontal
        buttonRow.spacing = 12
        buttonRow.distribution = .fillEqually

        let stack = UIStackView(arrangedSubviews: [timeLabel, presets, buttonRow])
        stack.axis = .vertical
        stack.spacing = 26
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 32),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -32)
        ])
    }

    override func viewWillDisappear(_ animated: Bool) {
        super.viewWillDisappear(animated)
        timer?.invalidate()
    }

    private func updateLabel() {
        timeLabel.text = String(format: "%02d:%02d", remaining / 60, remaining % 60)
    }

    @objc private func presetChanged(_ sender: UISegmentedControl) {
        let mins = [3, 5, 8, 10][sender.selectedSegmentIndex]
        remaining = mins * 60
        updateLabel()
    }

    @objc private func toggle() {
        if timer != nil {
            timer?.invalidate()
            timer = nil
            startButton.setTitle("Start", for: .normal)
        } else {
            startButton.setTitle("Pause", for: .normal)
            timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] t in
                guard let self = self else { return }
                if self.remaining > 0 {
                    self.remaining -= 1
                    self.updateLabel()
                } else {
                    t.invalidate()
                    self.timer = nil
                    self.startButton.setTitle("Start", for: .normal)
                    self.timeLabel.textColor = MTCTheme.gold
                }
            }
        }
    }

    @objc private func reset() {
        timer?.invalidate()
        timer = nil
        remaining = 300
        updateLabel()
        timeLabel.textColor = MTCTheme.textPrimary
        startButton.setTitle("Start", for: .normal)
    }
}

// MARK: - Random First Dealer

final class MTCFirstDealerViewController: MTCBaseViewController {

    private let resultTile = MTCTileView(tile: MTCTile(.wind, 0))
    private let resultLabel = UILabel.mtc("Tap to draw", font: MTCTheme.title(26))

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "First Dealer"

        resultTile.translatesAutoresizingMaskIntoConstraints = false
        resultLabel.textAlignment = .center

        let drawButton = MTCPrimaryButton(title: "Draw First Dealer")
        drawButton.addTarget(self, action: #selector(draw), for: .touchUpInside)
        drawButton.translatesAutoresizingMaskIntoConstraints = false

        let stack = UIStackView(arrangedSubviews: [resultTile, resultLabel, drawButton])
        stack.axis = .vertical
        stack.spacing = 26
        stack.alignment = .center
        stack.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(stack)
        NSLayoutConstraint.activate([
            stack.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            stack.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 40),
            stack.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -40),
            resultTile.widthAnchor.constraint(equalToConstant: 80),
            resultTile.heightAnchor.constraint(equalToConstant: MTCTileRenderer.height(forWidth: 80)),
            drawButton.widthAnchor.constraint(equalTo: stack.widthAnchor)
        ])
    }

    @objc private func draw() {
        let seat = Int.random(in: 0...3)
        let names = ["East", "South", "West", "North"]
        UIView.transition(with: resultTile, duration: 0.3, options: .transitionFlipFromTop) {
            self.resultTile.tile = MTCTile(.wind, seat)
        }
        resultLabel.text = "\(names[seat]) starts"
        resultLabel.textColor = MTCTheme.gold
    }
}
