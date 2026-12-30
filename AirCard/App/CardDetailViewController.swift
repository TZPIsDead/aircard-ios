import UIKit

final class CardDetailViewController: UIViewController {
    private let card: WalletCard
    private let engine = AirCardEngine.shared

    private let scrollView = UIScrollView()
    private let contentStack = UIStackView()
    private let previewImageView = UIImageView()
    private let nameLabel = UILabel()
    private let hashLabel = UILabel()
    private let statusLabel = UILabel()
    private let backupLabel = UILabel()
    private let chooseButton = UIButton(type: .system)
    private let applyButton = UIButton(type: .system)
    private let restoreButton = UIButton(type: .system)

    private var pendingPNG: Data?
    private var pendingPDF: Data?
    private var prepareGeneration = 0

    init(card: WalletCard) {
        self.card = card
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Card Skin"
        view.backgroundColor = .systemGroupedBackground

        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])

        contentStack.axis = .vertical
        contentStack.spacing = 16
        contentStack.alignment = .fill
        contentStack.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentStack)
        NSLayoutConstraint.activate([
            contentStack.topAnchor.constraint(equalTo: scrollView.topAnchor, constant: 16),
            contentStack.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor, constant: 20),
            contentStack.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor, constant: -20),
            contentStack.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor, constant: -24),
            contentStack.widthAnchor.constraint(equalTo: scrollView.widthAnchor, constant: -40),
        ])

        previewImageView.contentMode = .scaleAspectFill
        previewImageView.clipsToBounds = true
        previewImageView.layer.cornerRadius = 16
        previewImageView.layer.cornerCurve = .continuous
        previewImageView.backgroundColor = .tertiarySystemFill
        previewImageView.translatesAutoresizingMaskIntoConstraints = false
        previewImageView.heightAnchor.constraint(equalTo: previewImageView.widthAnchor, multiplier: 969.0 / 1536.0).isActive = true
        previewImageView.image = UIImage(systemName: "creditcard.fill")
        previewImageView.tintColor = .tertiaryLabel
        previewImageView.contentMode = .center

        nameLabel.text = card.name
        nameLabel.font = .preferredFont(forTextStyle: .title2).bold()
        nameLabel.numberOfLines = 0

        hashLabel.text = "\(card.detail)\n\(card.hash)"
        hashLabel.font = .preferredFont(forTextStyle: .footnote)
        hashLabel.textColor = .secondaryLabel
        hashLabel.numberOfLines = 0

        statusLabel.text = "Current Wallet artwork"
        statusLabel.font = .preferredFont(forTextStyle: .subheadline)
        statusLabel.textColor = .secondaryLabel
        statusLabel.numberOfLines = 0

        backupLabel.text = "Checking original backup…"
        backupLabel.font = .preferredFont(forTextStyle: .footnote)
        backupLabel.textColor = .secondaryLabel
        backupLabel.numberOfLines = 0

        configure(chooseButton, title: "Choose Artwork…", image: "photo.on.rectangle", style: .neutral)
        chooseButton.addTarget(self, action: #selector(chooseArtwork), for: .touchUpInside)

        configure(applyButton, title: "Apply Skin", image: "paintbrush.pointed.fill", style: .primary)
        applyButton.addTarget(self, action: #selector(applySkin), for: .touchUpInside)
        applyButton.isEnabled = false

        configure(restoreButton, title: "Restore Original", image: "arrow.uturn.backward", style: .restore)
        restoreButton.addTarget(self, action: #selector(restoreTapped), for: .touchUpInside)
        restoreButton.isEnabled = false

        let note = UILabel()
        note.text = "Artwork is written to cardBackgroundCombined@3x.png, @2x.png and .pdf inside the card's pass folder, then Wallet's rendered face caches are cleared. AirCard keeps a backup of the original files before overwriting them, so you can use Restore Original to put the original card face back. Force-close Wallet or reboot to see the new design. Apple Card uses dynamic vector rendering and cannot be skinned."
        note.font = .preferredFont(forTextStyle: .footnote)
        note.textColor = .secondaryLabel
        note.numberOfLines = 0

        contentStack.addArrangedSubview(previewImageView)
        contentStack.addArrangedSubview(nameLabel)
        contentStack.addArrangedSubview(hashLabel)
        contentStack.addArrangedSubview(statusLabel)
        contentStack.addArrangedSubview(backupLabel)
        contentStack.addArrangedSubview(chooseButton)
        contentStack.addArrangedSubview(applyButton)
        contentStack.addArrangedSubview(restoreButton)
        contentStack.addArrangedSubview(note)

        loadCurrentArtwork()
        refreshBackupState()
    }

    private enum ButtonStyle {
        case primary
        case neutral
        case restore
    }

    private func configure(_ button: UIButton, title: String, image: String, style: ButtonStyle) {
        var config = style == .primary ? UIButton.Configuration.filled() : UIButton.Configuration.gray()
        config.title = title
        config.image = UIImage(systemName: image)
        config.imagePadding = 8
        config.cornerStyle = .large
        if style == .restore {
            config.baseForegroundColor = .systemOrange
        }
        button.configuration = config
        button.translatesAutoresizingMaskIntoConstraints = false
        button.heightAnchor.constraint(greaterThanOrEqualToConstant: 50).isActive = true
    }

    private func loadCurrentArtwork() {
        let card = self.card
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let image = self?.engine.artworkImage(for: card, forceReload: true)
            DispatchQueue.main.async {
                guard let self else { return }
                if let image = image {
                    self.previewImageView.contentMode = .scaleAspectFill
                    self.previewImageView.tintColor = nil
                    self.previewImageView.image = image
                } else {
                    self.previewImageView.contentMode = .center
                    self.previewImageView.tintColor = .tertiaryLabel
                    self.previewImageView.image = UIImage(systemName: "creditcard.fill")
                }
            }
        }
    }

    private func refreshBackupState() {
        let card = self.card
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            let available = self?.engine.canRestoreOriginal(for: card) ?? false
            DispatchQueue.main.async {
                guard let self else { return }
                self.restoreButton.isEnabled = available
                self.backupLabel.text = available
                    ? "Original artwork backup found — Restore Original is available."
                    : "No AirCard backup found for this card yet. A backup is created when a skin is applied."
            }
        }
    }

    @objc private func chooseArtwork() {
        Haptics.light()
        presentPhotoPicker { [weak self] image in
            guard let self, let image = image else { return }
            let cropper = ImageCropperViewController(image: image) { [weak self] cropped in
                self?.prepareArtwork(cropped)
            }
            let nav = UINavigationController(rootViewController: cropper)
            nav.modalPresentationStyle = .fullScreen
            self.presentSafely(nav)
        }
    }

    private func prepareArtwork(_ image: UIImage) {
        prepareGeneration += 1
        let generation = prepareGeneration
        pendingPNG = nil
        pendingPDF = nil
        previewImageView.contentMode = .scaleAspectFill
        previewImageView.tintColor = nil
        previewImageView.image = image
        statusLabel.text = "Preparing artwork…"
        applyButton.isEnabled = false
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let png = CardAssets.pngData(from: image), let pdf = CardAssets.pdfData(from: png) else {
                DispatchQueue.main.async {
                    guard let self, self.prepareGeneration == generation else { return }
                    self.statusLabel.text = "Could not prepare artwork"
                    self.presentAlert(title: "Could not prepare artwork")
                }
                return
            }
            DispatchQueue.main.async {
                guard let self, self.prepareGeneration == generation else { return }
                self.pendingPNG = png
                self.pendingPDF = pdf
                self.statusLabel.text = "New artwork ready to apply"
                self.applyButton.isEnabled = true
            }
        }
    }

    @objc private func applySkin() {
        guard let png = pendingPNG, let pdf = pendingPDF else { return }
        Haptics.light()
        presentConfirm(
            title: "Apply skin to this card?",
            message: "The artwork will be written to \(card.name) and its Wallet render cache will be cleared. AirCard will keep a backup of the original files.",
            confirmTitle: "Apply Skin"
        ) { [weak self] in
            self?.performApply(png: png, pdf: pdf)
        }
    }

    private func performApply(png: Data, pdf: Data) {
        let card = self.card
        let progress = presentProgress(title: "Applying card skin")
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self else { return }
            do {
                try self.engine.applySkin(to: card, pngData: png, pdfData: pdf) { message in
                    DispatchQueue.main.async {
                        progress.update(progress: 0.5, message: message)
                    }
                }
                DispatchQueue.main.async {
                    progress.dismissProgress {
                        Haptics.success()
                        self.pendingPNG = nil
                        self.pendingPDF = nil
                        self.applyButton.isEnabled = false
                        self.statusLabel.text = "Skin applied — force-close Wallet or reboot to see it"
                        self.refreshBackupState()
                        self.presentAlert(
                            title: "Skin Applied",
                            message: "Force-close the Wallet app from the App Switcher (or reboot your iPhone) to see the new card design."
                        )
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    progress.dismissProgress {
                        Haptics.warning()
                        self.presentAlert(title: "Could Not Apply Skin", message: error.localizedDescription)
                    }
                }
            }
        }
    }

    @objc private func restoreTapped() {
        Haptics.light()
        presentConfirm(
            title: "Restore original card face?",
            message: "AirCard will write the original artwork back from its local backup (or remove artwork it created) and clear Wallet's render cache.",
            confirmTitle: "Restore Original",
            destructive: true
        ) { [weak self] in
            self?.performRestore()
        }
    }

    private func performRestore() {
        let card = self.card
        let progress = presentProgress(title: "Restoring original artwork")
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self else { return }
            do {
                let result = try self.engine.restoreOriginal(for: card) { message in
                    DispatchQueue.main.async {
                        progress.update(progress: 0.5, message: message)
                    }
                }
                DispatchQueue.main.async {
                    progress.dismissProgress {
                        Haptics.success()
                        self.pendingPNG = nil
                        self.pendingPDF = nil
                        self.applyButton.isEnabled = false
                        self.statusLabel.text = "Original artwork restored — force-close Wallet or reboot to see it"
                        self.loadCurrentArtwork()
                        self.refreshBackupState()
                        var message = "Restored \(result.restoredFiles.count) original file(s)"
                        if !result.removedFiles.isEmpty {
                            message += ", removed \(result.removedFiles.count) AirCard-created file(s)"
                        }
                        message += ", cleared \(result.clearedCaches) cache file(s).\n\nForce-close the Wallet app from the App Switcher (or reboot your iPhone) to see the original card face."
                        self.presentAlert(title: "Original Artwork Restored", message: message)
                    }
                }
            } catch {
                DispatchQueue.main.async {
                    progress.dismissProgress {
                        Haptics.warning()
                        self.presentAlert(title: "Could Not Restore", message: error.localizedDescription)
                    }
                }
            }
        }
    }
}
