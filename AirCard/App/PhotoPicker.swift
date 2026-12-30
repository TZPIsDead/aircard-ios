import UIKit
import PhotosUI
import UniformTypeIdentifiers
import ObjectiveC

/// Small wrapper around PHPickerViewController that returns one UIImage.
final class PhotoPicker: NSObject, PHPickerViewControllerDelegate {
    private let onPick: (UIImage?) -> Void
    private weak var presenter: UIViewController?

    init(presenter: UIViewController, onPick: @escaping (UIImage?) -> Void) {
        self.presenter = presenter
        self.onPick = onPick
        super.init()
    }

    func present() {
        var configuration = PHPickerConfiguration()
        configuration.filter = .images
        configuration.selectionLimit = 1
        let picker = PHPickerViewController(configuration: configuration)
        picker.delegate = self
        presenter?.presentSafely(picker)
    }

    private func finish(_ picker: PHPickerViewController, image: UIImage?) {
        let presenter = self.presenter
        let callback = self.onPick
        DispatchQueue.main.async {
            picker.dismiss(animated: true) {
                if let presenter {
                    objc_setAssociatedObject(presenter, &photoPickerAssociationKey, nil, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                }
                callback(image)
            }
        }
    }

    func picker(_ picker: PHPickerViewController, didFinishPicking results: [PHPickerResult]) {
        guard let result = results.first else {
            finish(picker, image: nil)
            return
        }
        let provider = result.itemProvider
        if provider.canLoadObject(ofClass: UIImage.self) {
            provider.loadObject(ofClass: UIImage.self) { [weak self] object, _ in
                if let image = object as? UIImage {
                    self?.finish(picker, image: image)
                } else {
                    self?.loadViaDataRepresentation(provider: provider, picker: picker)
                }
            }
        } else {
            loadViaDataRepresentation(provider: provider, picker: picker)
        }
    }

    private func loadViaDataRepresentation(provider: NSItemProvider, picker: PHPickerViewController) {
        guard provider.hasItemConformingToTypeIdentifier(UTType.image.identifier) else {
            finish(picker, image: nil)
            return
        }
        provider.loadDataRepresentation(forTypeIdentifier: UTType.image.identifier) { [weak self] data, _ in
            let image = data.flatMap(UIImage.init(data:))
            self?.finish(picker, image: image)
        }
    }
}

private var photoPickerAssociationKey: UInt8 = 0

extension UIViewController {
    func presentPhotoPicker(completion: @escaping (UIImage?) -> Void) {
        let picker = PhotoPicker(presenter: self, onPick: completion)
        objc_setAssociatedObject(self, &photoPickerAssociationKey, picker, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        picker.present()
    }
}
