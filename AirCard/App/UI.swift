import UIKit

enum Haptics {
    static func light() {
        UIImpactFeedbackGenerator(style: .light).impactOccurred()
    }

    static func success() {
        UINotificationFeedbackGenerator().notificationOccurred(.success)
    }

    static func warning() {
        UINotificationFeedbackGenerator().notificationOccurred(.warning)
    }
}

extension UIViewController {
    func presentAlert(title: String, message: String? = nil, completion: (() -> Void)? = nil) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in completion?() })
        presentSafely(alert)
    }

    func presentConfirm(
        title: String,
        message: String,
        confirmTitle: String,
        destructive: Bool = false,
        onConfirm: @escaping () -> Void
    ) {
        let alert = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alert.addAction(UIAlertAction(title: "Cancel", style: .cancel))
        alert.addAction(UIAlertAction(title: confirmTitle, style: destructive ? .destructive : .default) { _ in
            onConfirm()
        })
        presentSafely(alert)
    }

    func presentSafely(_ viewController: UIViewController, shouldPresent: (() -> Bool)? = nil) {
        if let shouldPresent, !shouldPresent() { return }
        var current: UIViewController = self
        while let presented = current.presentedViewController {
            if presented.isBeingDismissed {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { [weak self] in
                    self?.presentSafely(viewController, shouldPresent: shouldPresent)
                }
                return
            }
            current = presented
        }
        if current.isBeingPresented || current.isBeingDismissed {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.15) { [weak self] in
                self?.presentSafely(viewController, shouldPresent: shouldPresent)
            }
            return
        }
        current.present(viewController, animated: true)
    }

    func presentProgress(title: String) -> ProgressViewController {
        let controller = ProgressViewController(title: title)
        controller.modalPresentationStyle = .overFullScreen
        controller.modalTransitionStyle = .crossDissolve
        presentSafely(controller) { [weak controller] in
            guard let controller else { return false }
            return !controller.isDismissRequested
        }
        return controller
    }

    func presentShareSheet(items: [Any]) {
        let activity = UIActivityViewController(activityItems: items, applicationActivities: nil)
        if let popover = activity.popoverPresentationController {
            popover.sourceView = view
            popover.sourceRect = CGRect(x: view.bounds.midX, y: view.bounds.midY, width: 1, height: 1)
            popover.permittedArrowDirections = []
        }
        presentSafely(activity)
    }
}

/// Simple blocking progress overlay used while writing cards or themes.
final class ProgressViewController: UIViewController {
    private let titleLabel = UILabel()
    private let messageLabel = UILabel()
    private let progressView = UIProgressView(progressViewStyle: .default)
    private let container = UIView()
    private(set) var isDismissRequested = false

    init(title: String) {
        super.init(nibName: nil, bundle: nil)
        titleLabel.text = title
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = UIColor.black.withAlphaComponent(0.35)

        container.backgroundColor = .secondarySystemBackground
        container.layer.cornerRadius = 18
        container.layer.cornerCurve = .continuous
        container.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(container)

        titleLabel.font = .preferredFont(forTextStyle: .headline)
        titleLabel.textAlignment = .center
        titleLabel.numberOfLines = 0

        messageLabel.font = .preferredFont(forTextStyle: .footnote)
        messageLabel.textColor = .secondaryLabel
        messageLabel.textAlignment = .center
        messageLabel.numberOfLines = 3
        messageLabel.text = "Preparing…"

        progressView.progress = 0

        let stack = UIStackView(arrangedSubviews: [titleLabel, messageLabel, progressView])
        stack.axis = .vertical
        stack.spacing = 12
        stack.translatesAutoresizingMaskIntoConstraints = false
        container.addSubview(stack)

        NSLayoutConstraint.activate([
            container.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            container.centerYAnchor.constraint(equalTo: view.centerYAnchor),
            container.leadingAnchor.constraint(greaterThanOrEqualTo: view.leadingAnchor, constant: 32),
            container.trailingAnchor.constraint(lessThanOrEqualTo: view.trailingAnchor, constant: -32),
            container.widthAnchor.constraint(lessThanOrEqualToConstant: 340),
            stack.topAnchor.constraint(equalTo: container.topAnchor, constant: 20),
            stack.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -20),
            stack.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 20),
            stack.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -20),
        ])
    }

    func update(progress: Float, message: String) {
        guard isViewLoaded else { return }
        progressView.setProgress(max(0, min(1, progress)), animated: true)
        messageLabel.text = message
    }

    func dismissProgress(completion: (() -> Void)? = nil) {
        isDismissRequested = true
        if isBeingPresented {
            if let coordinator = transitionCoordinator {
                coordinator.animate(alongsideTransition: nil) { [weak self] _ in
                    self?.finishDismiss(completion: completion)
                }
            } else {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) { [weak self] in
                    self?.dismissProgress(completion: completion)
                }
            }
            return
        }
        finishDismiss(completion: completion)
    }

    private func finishDismiss(completion: (() -> Void)?) {
        if let presenter = presentingViewController {
            presenter.dismiss(animated: true, completion: completion)
        } else {
            completion?()
        }
    }
}

extension UIFont {
    func bold() -> UIFont {
        UIFont(descriptor: fontDescriptor.withSymbolicTraits(.traitBold) ?? fontDescriptor, size: pointSize)
    }
}
