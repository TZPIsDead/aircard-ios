import UIKit

enum CardAssets {
    static let size = CGSize(width: 1536, height: 969)

    /// Aspect-fills any image into the 1536x969 Wallet card artwork size and
    /// returns PNG data.
    static func pngData(from image: UIImage) -> Data? {
        let target = size
        if image.size == target && image.scale == 1 && image.imageOrientation == .up,
           let direct = image.pngData() {
            return direct
        }
        let format = UIGraphicsImageRendererFormat()
        format.scale = 1
        format.opaque = false
        let rendered = UIGraphicsImageRenderer(size: target, format: format).image { _ in
            let imgW = max(1, image.size.width)
            let imgH = max(1, image.size.height)
            let scale = max(target.width / imgW, target.height / imgH)
            let drawW = imgW * scale
            let drawH = imgH * scale
            let rect = CGRect(
                x: (target.width - drawW) / 2.0,
                y: (target.height - drawH) / 2.0,
                width: drawW,
                height: drawH
            )
            image.draw(in: rect)
        }
        return rendered.pngData()
    }

    /// Renders the card artwork into a single-page PDF, matching the
    /// `cardBackgroundCombined.pdf` asset written by the macOS app.
    static func pdfData(from pngData: Data) -> Data? {
        guard let image = UIImage(data: pngData) else { return nil }
        let bounds = CGRect(origin: .zero, size: size)
        let format = UIGraphicsPDFRendererFormat()
        let renderer = UIGraphicsPDFRenderer(bounds: bounds, format: format)
        return renderer.pdfData { context in
            context.beginPage()
            image.draw(in: bounds)
        }
    }
}
