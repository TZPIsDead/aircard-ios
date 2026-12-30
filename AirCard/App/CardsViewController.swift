import UIKit

final class CardsViewController: UIViewController, UITableViewDataSource, UITableViewDelegate {
    private let engine = AirCardEngine.shared
    private let tableView = UITableView(frame: .zero, style: .insetGrouped)
    private let refreshControl = UIRefreshControl()
    private let emptyView = UIView()
    private let emptyTitleLabel = UILabel()
    private let emptyMessageLabel = UILabel()
    private let statusButton = UIBarButtonItem()
    private var bulkButton = UIBarButtonItem()
    private var cards: [WalletCard] = []
    private var isRefreshing = false

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Cards"
        navigationItem.largeTitleDisplayMode = .always

        statusButton.target = self
        statusButton.action = #selector(statusTapped)
        statusButton.image = UIImage(systemName: "checkmark.circle.fill")
        statusButton.tintColor = .systemGreen
        statusButton.accessibilityLabel = "File access ready"

        bulkButton = UIBarButtonItem(
            image: UIImage(systemName: "square.stack.3d.up"),
            style: .plain,
            target: self,
            action: #selector(bulkApplyTapped)
        )
        bulkButton.accessibilityLabel = "Bulk apply"
        bulkButton.isEnabled = false

        let refreshButton = UIBarButtonItem(
            image: UIImage(systemName: "arrow.clockwise"),
            style: .plain,
            target: self,
            action: #selector(refreshTapped)
        )
        refreshButton.accessibilityLabel = "Refresh cards"
        navigationItem.rightBarButtonItems = [statusButton, refreshButton, bulkButton]

        tableView.translatesAutoresizingMaskIntoConstraints = false
        tableView.dataSource = self
        tableView.delegate = self
        tableView.register(CardCell.self, forCellReuseIdentifier: CardCell.reuseIdentifier)
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 96
        tableView.refreshControl = refreshControl
        refreshControl.addTarget(self, action: #selector(refreshTapped), for: .valueChanged)
        view.addSubview(tableView)

        NSLayoutConstraint.activate([
            tableView.topAnchor.constraint(equalTo: view.topAnchor),
            tableView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            tableView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            tableView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])

        setupEmptyView()
        refresh()
    }

    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        if !isRefreshing {
            refresh(showSpinner: false)
        }
    }

    private func setupEmptyView() {
        let icon = UIImageView(image: UIImage(systemName: "creditcard"))
        icon.tintColor = .tertiaryLabel
        icon.contentMode = .scaleAspectFit
        icon.translatesAutoresizingMaskIntoConstraints = false

        emptyTitleLabel.text = "No card faces found"
        emptyTitleLabel.font = .preferredFont(forTextStyle: .headline)
        emptyTitleLabel.textAlignment = .center
        emptyTitleLabel.numberOfLines = 0

        emptyMessageLabel.text = "Only payment and transit card faces are shown — boarding passes, tickets, keys and generic passes are hidden. Open Wallet once so iOS populates its cache, then pull to refresh."
        emptyMessageLabel.font = .preferredFont(forTextStyle: .subheadline)
        emptyMessageLabel.textColor = .secondaryLabel
        emptyMessageLabel.numberOfLines = 0
        emptyMessageLabel.textAlignment = .center

        let button = UIButton(type: .system)
        button.setTitle("Refresh", for: .normal)
        button.titleLabel?.font = .preferredFont(forTextStyle: .subheadline).bold()
        button.addTarget(self, action: #selector(refreshTapped), for: .touchUpInside)

        let stack = UIStackView(arrangedSubviews: [icon, emptyTitleLabel, emptyMessageLabel, button])
        stack.axis = .vertical
        stack.spacing = 10
        stack.alignment = .fill
        stack.translatesAutoresizingMaskIntoConstraints = false
        emptyView.addSubview(stack)
        NSLayoutConstraint.activate([
            icon.heightAnchor.constraint(equalToConstant: 54),
            stack.centerYAnchor.constraint(equalTo: emptyView.centerYAnchor, constant: -30),
            stack.leadingAnchor.constraint(equalTo: emptyView.leadingAnchor, constant: 32),
            stack.trailingAnchor.constraint(equalTo: emptyView.trailingAnchor, constant: -32),
        ])
        emptyView.isHidden = true
        tableView.backgroundView = emptyView
    }

    @objc private func statusTapped() {
        Haptics.light()
        NotificationCenter.default.post(name: .airCardSelectTab, object: 1)
    }

    @objc private func refreshTapped() {
        refresh(showSpinner: true)
    }

    private func refresh(showSpinner: Bool = true) {
        guard !isRefreshing else { return }
        isRefreshing = true
        if showSpinner { refreshControl.beginRefreshing() }
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self else { return }
            let status = self.engine.accessStatus()
            let result = Result { try self.engine.scanCards() }
            DispatchQueue.main.async {
                self.isRefreshing = false
                self.refreshControl.endRefreshing()
                self.apply(status: status, result: result)
            }
        }
    }

    private func apply(status: AccessStatus, result: Result<[WalletCard], Error>) {
        switch result {
        case .success(let cards):
            self.cards = cards
            updateStatusIcon(status: status, hasError: false)
            emptyTitleLabel.text = "No card faces found"
            emptyMessageLabel.text = "Only payment and transit card faces are shown — boarding passes, tickets, keys and generic passes are hidden. Open Wallet once so iOS populates its cache, then pull to refresh."
            emptyView.isHidden = !cards.isEmpty
            tableView.reloadData()
            bulkButton.isEnabled = !cards.isEmpty
        case .failure(let error):
            let message = error.localizedDescription
            let accessReady = status.isReady
            let missingFolder = message.lowercased().contains("doesn’t exist") ||
                message.lowercased().contains("doesn't exist") ||
                message.lowercased().contains("no such file")
            self.cards = []
            if missingFolder && accessReady {
                updateStatusIcon(status: status, hasError: false)
                emptyTitleLabel.text = "No card faces found"
                emptyMessageLabel.text = "Open Wallet once so iOS populates its cache, then pull to refresh."
            } else {
                updateStatusIcon(status: status, hasError: true)
                emptyTitleLabel.text = "File access needed"
                emptyMessageLabel.text = message
            }
            emptyView.isHidden = false
            tableView.reloadData()
            bulkButton.isEnabled = false
        }
    }

    private func updateStatusIcon(status: AccessStatus, hasError: Bool) {
        let ready = !hasError && status.isReady
        if ready {
            statusButton.image = UIImage(systemName: "checkmark.circle.fill")
            statusButton.tintColor = .systemGreen
            statusButton.accessibilityLabel = "File access ready"
        } else {
            statusButton.image = UIImage(systemName: "exclamationmark.triangle.fill")
            statusButton.tintColor = .systemOrange
            statusButton.accessibilityLabel = "File access needs attention"
        }
    }

    // MARK: - Table

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        cards.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: CardCell.reuseIdentifier, for: indexPath) as! CardCell
        let card = cards[indexPath.row]
        if let cached = engine.cachedArtworkImage(for: card, maxPixelSize: 420) {
            cell.configure(card: card, image: cached)
            return cell
        }
        cell.configure(card: card, image: nil)
        let hash = card.hash
        DispatchQueue.global(qos: .userInitiated).async { [weak self, weak cell] in
            let image = self?.engine.artworkImage(for: card, maxPixelSize: 420)
            DispatchQueue.main.async {
                guard let cell, cell.representedHash == hash else { return }
                cell.setImage(image)
            }
        }
        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        tableView.deselectRow(at: indexPath, animated: true)
        let card = cards[indexPath.row]
        navigationController?.pushViewController(CardDetailViewController(card: card), animated: true)
    }

    func tableView(_ tableView: UITableView, titleForHeaderInSection section: Int) -> String? {
        cards.isEmpty ? nil : "\(cards.count) Card Face\(cards.count == 1 ? "" : "s")"
    }

    func tableView(_ tableView: UITableView, titleForFooterInSection section: Int) -> String? {
        cards.isEmpty ? nil : "Only payment and transit card faces are listed; boarding passes, tickets, keys and generic passes are filtered out. Tap a card to apply artwork or restore its original face. Force-close Wallet (or reboot) after flashing to see the new design."
    }

    // MARK: - Bulk apply

    @objc private func bulkApplyTapped() {
        guard !cards.isEmpty else { return }
        Haptics.light()
        presentPhotoPicker { [weak self] image in
            guard let self, let image = image else { return }
            let cropper = ImageCropperViewController(image: image) { [weak self] cropped in
                self?.confirmBulkApply(cropped: cropped)
            }
            let nav = UINavigationController(rootViewController: cropper)
            nav.modalPresentationStyle = .fullScreen
            self.presentSafely(nav)
        }
    }

    private func confirmBulkApply(cropped: UIImage) {
        let count = cards.count
        presentConfirm(
            title: "Apply to all \(count) cards?",
            message: "The same artwork will be written to every card and each card's rendered cache will be cleared.",
            confirmTitle: "Apply to All"
        ) { [weak self] in
            self?.applyBulk(cropped: cropped)
        }
    }

    private func applyBulk(cropped: UIImage) {
        guard let png = CardAssets.pngData(from: cropped), let pdf = CardAssets.pdfData(from: png) else {
            presentAlert(title: "Could not prepare artwork", message: "The selected image could not be rendered at card size.")
            return
        }
        let targets = cards
        let progress = presentProgress(title: "Applying artwork to \(targets.count) cards")
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self else { return }
            var succeeded: [String] = []
            var failures: [String] = []
            for (index, card) in targets.enumerated() {
                DispatchQueue.main.async {
                    progress.update(
                        progress: Float(index) / Float(max(1, targets.count)),
                        message: "Updating \(card.name)…"
                    )
                }
                do {
                    try self.engine.applySkin(to: card, pngData: png, pdfData: pdf) { _ in }
                    succeeded.append(card.name)
                } catch {
                    failures.append("\(card.name): \(error.localizedDescription)")
                }
            }
            DispatchQueue.main.async {
                progress.dismissProgress {
                    Haptics.success()
                    var message = "Updated \(succeeded.count) of \(targets.count) cards.\n\nForce-close the Wallet app from the App Switcher (or reboot) to see the new card design."
                    if !failures.isEmpty {
                        message += "\n\nFailed:\n" + failures.prefix(5).joined(separator: "\n")
                    }
                    self.presentAlert(title: failures.isEmpty ? "Skins Applied" : "Partially Applied", message: message)
                    self.refresh()
                }
            }
        }
    }
}

final class CardCell: UITableViewCell {
    static let reuseIdentifier = "CardCell"

    private let cardImageView = UIImageView()
    private let nameLabel = UILabel()
    private let detailLabel = UILabel()
    private(set) var representedHash: String?

    override init(style: UITableViewCell.CellStyle, reuseIdentifier: String?) {
        super.init(style: style, reuseIdentifier: reuseIdentifier)
        accessoryType = .disclosureIndicator

        cardImageView.translatesAutoresizingMaskIntoConstraints = false
        cardImageView.contentMode = .center
        cardImageView.clipsToBounds = true
        cardImageView.layer.cornerRadius = 10
        cardImageView.layer.cornerCurve = .continuous
        cardImageView.backgroundColor = .tertiarySystemFill

        nameLabel.font = .preferredFont(forTextStyle: .headline)
        nameLabel.numberOfLines = 2
        nameLabel.lineBreakMode = .byTruncatingTail

        detailLabel.font = .preferredFont(forTextStyle: .footnote)
        detailLabel.textColor = .secondaryLabel
        detailLabel.numberOfLines = 2
        detailLabel.lineBreakMode = .byTruncatingTail

        let textStack = UIStackView(arrangedSubviews: [nameLabel, detailLabel])
        textStack.axis = .vertical
        textStack.spacing = 4
        textStack.alignment = .leading
        textStack.translatesAutoresizingMaskIntoConstraints = false

        contentView.addSubview(cardImageView)
        contentView.addSubview(textStack)

        let aspect = cardImageView.heightAnchor.constraint(
            equalTo: cardImageView.widthAnchor,
            multiplier: 969.0 / 1536.0
        )
        NSLayoutConstraint.activate([
            cardImageView.leadingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.leadingAnchor),
            cardImageView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 10),
            cardImageView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -10),
            cardImageView.widthAnchor.constraint(equalToConstant: 120),
            aspect,
            textStack.leadingAnchor.constraint(equalTo: cardImageView.trailingAnchor, constant: 12),
            textStack.trailingAnchor.constraint(equalTo: contentView.layoutMarginsGuide.trailingAnchor),
            textStack.centerYAnchor.constraint(equalTo: contentView.centerYAnchor),
            textStack.topAnchor.constraint(greaterThanOrEqualTo: contentView.topAnchor, constant: 8),
            textStack.bottomAnchor.constraint(lessThanOrEqualTo: contentView.bottomAnchor, constant: -8),
        ])
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    override func prepareForReuse() {
        super.prepareForReuse()
        representedHash = nil
        nameLabel.text = nil
        detailLabel.text = nil
        cardImageView.image = nil
        cardImageView.backgroundColor = .tertiarySystemFill
        cardImageView.tintColor = .tertiaryLabel
        cardImageView.contentMode = .center
    }

    func configure(card: WalletCard, image: UIImage?) {
        representedHash = card.hash
        nameLabel.text = card.name
        detailLabel.text = card.detail
        setImage(image)
    }

    func setImage(_ image: UIImage?) {
        if let image = image {
            cardImageView.contentMode = .scaleAspectFill
            cardImageView.tintColor = nil
            cardImageView.image = image
            cardImageView.backgroundColor = .tertiarySystemFill
        } else {
            cardImageView.contentMode = .center
            cardImageView.tintColor = .tertiaryLabel
            cardImageView.image = UIImage(systemName: "creditcard.fill")
            cardImageView.backgroundColor = .tertiarySystemFill
        }
    }
}
