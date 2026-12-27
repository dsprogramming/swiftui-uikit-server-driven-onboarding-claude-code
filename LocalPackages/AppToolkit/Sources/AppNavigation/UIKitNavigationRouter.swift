#if canImport(UIKit)
import UIKit

public final class UIKitNavigationRouter: NavigationRouter {
    public var onTopScreenChanged: ((Int) -> Void)?

    private let navigationController: UINavigationController
    private var backObserver: NavigationBackObserver?

    public init(navigationController: UINavigationController) {
        self.navigationController = navigationController
        let observer = NavigationBackObserver { [weak self] index in
            self?.onTopScreenChanged?(index)
        }
        self.backObserver = observer
        navigationController.delegate = observer
    }

    public func setStack(_ screens: [NavigationScreen]) {
        navigationController.setViewControllers(screens, animated: false)
    }

    /// Closes the keyboard before the screen under it is left.
    /// Otherwise UIKit gives the field its focus back on return, but the screen is laid out as if there were no keyboard, which then covers its action.
    public func push(_ screen: NavigationScreen) {
        navigationController.view.endEditing(true)
        navigationController.pushViewController(screen, animated: true)
    }

    public func pop(to index: Int) {
        let screens = navigationController.viewControllers
        guard screens.dropLast().indices.contains(index) else { return }
        navigationController.popToViewController(screens[index], animated: true)
    }
}
#endif
