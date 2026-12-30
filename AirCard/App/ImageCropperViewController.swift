import UIKit

/// Interactive pan/zoom cropper that renders artwork at the Wallet card size
/// (1536x969).
final class ImageCropperViewController: UIViewController, UIScrollViewDelegate {
    private let image: UIImage
    private let onCrop: (UIImage) -> Void

    private let scrollView = UIScrollView()
    private let imageView = UIImageView()
    private let dimLayer = CAShapeLayer()
    private let borderLayer = CAShapeLayer()
    private let hintLabel = UILabel()

    private let aspect: CGFloat = 1536.0 / 969.0
    private var cropRect: CGRect = .zero
    private var configured = false

    init(image: UIImage, onCrop: @escaping (UIImage) -> Void) {
        self.image = image
        self.onCrop = onCrop
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { nil }

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Frame Artwork"
        view.backgroundColor = .black

        navigationItem.leftBarButtonItem = UIBarButtonItem(title: "Cancel", style: .plain, target: self, action: #selector(cancelTapped))
        navigationItem.rightBarButtonItem = UIBarButtonItem(title: "Use Photo", style: .done, target: self, action: #selector(useTapped))

        scrollView.delegate = self
        scrollView.showsVerticalScrollIndicator = false
        scrollView.showsHorizontalScrollIndicator = false
        scrollView.bouncesZoom = true
        scrollView.decelerationRate = .fast
        scrollView.contentInsetAdjustmentBehavior = .never
        scrollView.backgroundColor = .black
        scrollView.clipsToBounds = false
        view.clipsToBounds = true
        view.addSubview(scrollView)

        imageView.contentMode = .scaleAspectFill
        imageView.image = image
        scrollView.addSubview(imageView)

        dimLayer.fillRule = .evenOdd
        dimLayer.fillColor = UIColor.black.withAlphaComponent(0.62).cgColor
        view.layer.addSublayer(dimLayer)

        borderLayer.fillColor = UIColor.clear.cgColor
        borderLayer.strokeColor = UIColor.white.withAlphaComponent(0.9).cgColor
        borderLayer.lineWidth = 1.5
        view.layer.addSublayer(borderLayer)

        hintLabel.text = "Pinch and drag to frame the card artwork"
        hintLabel.font = .preferredFont(forTextStyle: .footnote)
        hintLabel.textColor = .white.withAlphaComponent(0.8)
        hintLabel.textAlignment = .center
        hintLabel.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(hintLabel)

        NSLayoutConstraint.activate([
            hintLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 16),
            hintLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -16),
            hintLabel.bottomAnchor.constraint(equalTo: view.safeAreaLayoutGuide.bottomAnchor, constant: -12),
        ])

        let doubleTap = UITapGestureRecognizer(target: self, action: #selector(doubleTapped(_:)))
        doubleTap.numberOfTapsRequired = 2
        scrollView.addGestureRecognizer(doubleTap)
    }

    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        let topInset = view.safeAreaInsets.top + 16
        let bottomInset = view.safeAreaInsets.bottom + 44
        let availableWidth = view.bounds.width - 24
        let availableHeight = view.bounds.height - topInset - bottomInset
        guard availableWidth > 0, availableHeight > 0 else { return }

        var width = availableWidth
        var height = width / aspect
        if height > availableHeight {
            height = availableHeight
            width = height * aspect
        }
        let newRect = CGRect(
            x: (view.bounds.width - width) / 2,
            y: topInset + (availableHeight - height) / 2,
            width: width,
            height: height
        )
        guard newRect != cropRect else { return }
        cropRect = newRect
        scrollView.frame = cropRect
        updateOverlay()
        configured = false
        configureZoomIfNeeded()
    }

    private func updateOverlay() {
        let fullPath = UIBezierPath(rect: view.bounds)
        let cutout = UIBezierPath(roundedRect: cropRect, cornerRadius: 12)
        fullPath.append(cutout)
        dimLayer.path = fullPath.cgPath
        dimLayer.frame = view.bounds
        borderLayer.path = cutout.cgPath
        borderLayer.frame = view.bounds
    }

    private func configureZoomIfNeeded() {
        guard !configured, cropRect.width > 0, image.size.width > 0, image.size.height > 0 else { return }
        configured = true
        imageView.frame = CGRect(origin: .zero, size: image.size)
        scrollView.contentSize = image.size
        let minZoom = max(cropRect.width / image.size.width, cropRect.height / image.size.height)
        scrollView.minimumZoomScale = minZoom
        scrollView.maximumZoomScale = minZoom * 5.0
        scrollView.zoomScale = minZoom
        centerContent()
    }

    private func centerContent() {
        let scaled = scrollView.contentSize
        scrollView.contentOffset = CGPoint(
            x: max(0, (scaled.width - scrollView.bounds.width) / 2),
            y: max(0, (scaled.height - scrollView.bounds.height) / 2)
        )
    }

    func viewForZooming(in scrollView: UIScrollView) -> UIView? {
        imageView
    }

    @objc private func doubleTapped(_ gesture: UITapGestureRecognizer) {
        if scrollView.zoomScale > scrollView.minimumZoomScale * 1.5 {
            scrollView.setZoomScale(scrollView.minimumZoomScale, animated: true)
        } else {
            let target = min(scrollView.maximumZoomScale, scrollView.minimumZoomScale * 2.5)
            scrollView.setZoomScale(target, animated: true)
        }
    }

    @objc private func cancelTapped() {
        dismiss(animated: true)
    }

    @objc private func useTapped() {
        guard image.size.width > 0, image.size.height > 0, scrollView.zoomScale > 0 else { return }
        let scale = max(scrollView.zoomScale, scrollView.minimumZoomScale)
        let visibleWidth = min(scrollView.bounds.width / scale, image.size.width)
        let visibleHeight = min(scrollView.bounds.height / scale, image.size.height)
        guard visibleWidth > 0, visibleHeight > 0 else { return }

        // Clamp origin inside image bounds while preserving the exact crop
        // aspect ratio so bouncing at edges never stretches the output.
        let maxX = max(0, image.size.width - visibleWidth)
        let maxY = max(0, image.size.height - visibleHeight)
        let originX = min(max(0, scrollView.contentOffset.x / scale), maxX)
        let originY = min(max(0, scrollView.contentOffset.y / scale), maxY)
        let cropRegion = CGRect(x: originX, y: originY, width: visibleWidth, height: visibleHeight)

        let outputSize = CardAssets.size
        let drawScale = max(outputSize.width / cropRegion.width, outputSize.height / cropRegion.height)
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        let rendered = UIGraphicsImageRenderer(size: outputSize, format: format).image { _ in
            let drawRect = CGRect(
                x: -cropRegion.minX * drawScale + (outputSize.width - cropRegion.width * drawScale) / 2.0,
                y: -cropRegion.minY * drawScale + (outputSize.height - cropRegion.height * drawScale) / 2.0,
                width: image.size.width * drawScale,
                height: image.size.height * drawScale
            )
            image.draw(in: drawRect)
        }
        Haptics.light()
        let callback = onCrop
        dismiss(animated: true) {
            callback(rendered)
        }
    }
}
