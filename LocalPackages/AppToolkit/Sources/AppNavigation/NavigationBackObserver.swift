#if canImport(UIKit)
import UIKit

/// Reports the visible stack index because `didShow` fires for pushes and interactive pops alike.
final class NavigationBackObserver: NSObject, UINavigationControllerDelegate {
    private let onTopScreenChanged: (Int) -> Void

    init(onTopScreenChanged: @escaping (Int) -> Void) {
        self.onTopScreenChanged = onTopScreenChanged
    }

    func navigationController(
        _ navigationController: UINavigationController,
        didShow viewController: UIViewController,
        animated: Bool
    ) {
        guard let index = navigationController.viewControllers.firstIndex(of: viewController) else { return }
        onTopScreenChanged(index)
    }
}
#endif
