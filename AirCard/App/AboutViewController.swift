import UIKit

final class AboutViewController: UIViewController {
    private let textView = UITextView()

    override func viewDidLoad() {
        super.viewDidLoad()
        title = "Credits & Licenses"
        view.backgroundColor = .systemBackground

        textView.isEditable = false
        textView.isSelectable = true
        textView.dataDetectorTypes = .link
        textView.backgroundColor = .clear
        textView.textContainerInset = UIEdgeInsets(top: 16, left: 20, bottom: 24, right: 20)
        textView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(textView)
        NSLayoutConstraint.activate([
            textView.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor),
            textView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            textView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            textView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
        ])
        textView.attributedText = makeContent()
        textView.linkTextAttributes = [.foregroundColor: UIColor.systemBlue]
    }

    private func makeContent() -> NSAttributedString {
        let output = NSMutableAttributedString()
        let bodyFont = UIFont.preferredFont(forTextStyle: .subheadline)
        let bodyColor = UIColor.label

        func addHeading(_ text: String) {
            let paragraph = NSMutableParagraphStyle()
            paragraph.paragraphSpacingBefore = output.length == 0 ? 0 : 18
            paragraph.paragraphSpacing = 6
            output.append(NSAttributedString(
                string: "\(text)\n",
                attributes: [.font: UIFont.preferredFont(forTextStyle: .headline), .foregroundColor: bodyColor, .paragraphStyle: paragraph]
            ))
        }

        func addBody(_ text: String) {
            let paragraph = NSMutableParagraphStyle()
            paragraph.paragraphSpacing = 8
            paragraph.lineSpacing = 2
            output.append(NSAttributedString(
                string: "\(text)\n",
                attributes: [.font: bodyFont, .foregroundColor: bodyColor, .paragraphStyle: paragraph]
            ))
        }

        addHeading("AirCard iOS")
        addBody("Card-only native on-device Apple Wallet card skinner for iOS 15–27.3, built with UIKit (no SwiftUI). Unlike the macOS AirCard app, the iOS app reads and writes Wallet card artwork directly on the device through a sandbox escape — no USB cable or Mac required.")
        addBody("Card detection lists /private/var/mobile/Library/Passes/Cards directly and keeps only payment and transit card faces; boarding passes, event tickets, coupons, generic passes and keys are filtered out. Wallet card artwork is written as cardBackgroundCombined@3x.png, @2x.png and .pdf, then FrontFace, PlaceHolder and Preview caches are removed.")
        addBody("Before overwriting original files, AirCard stores backups in its Documents/Backups folder (visible in the system Files app under On My iPhone → AirCard → Backups). Each card's detail page includes Restore Original, which writes the backed-up artwork back (or removes files AirCard created) and clears Wallet's render cache.")

        addHeading("Sandbox access layer (GPL-3.0-or-later)")
        addBody("The embedded file-access layer is a subset of WQ Files (worse_query) by kolbicz, used under GPL-3.0-or-later, and includes hotd0g by Simon Münch (lostfnm). Because this app links GPL-3.0-or-later code, the iOS app is distributed under GPL-3.0-or-later.")

        addHeading("Credits")
        addBody("• hotd0g by Simon Münch (lostfnm): https://github.com/lostfnm/hotd0g\n• worse_query by Taj C (forcequit): https://github.com/forcequitOS/worse_query\n• WQ Files by kolbicz: https://github.com/kolbicz/WQFiles\n• SimLink by missuo (iOS integration reference): https://github.com/missuo/SimLink")

        addHeading("Disclaimer")
        addBody("This project is not affiliated with, endorsed by, or sponsored by Apple Inc. Apple, iPhone, iOS, Apple Pay and Apple Wallet are trademarks of Apple Inc. Use at your own risk. Modifying Wallet pass files may affect system stability; keep a backup and avoid updating to patched iOS versions if you rely on these tools.")
        return output
    }
}
