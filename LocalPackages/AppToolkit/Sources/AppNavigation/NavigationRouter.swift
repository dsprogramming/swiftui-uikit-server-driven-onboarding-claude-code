#if canImport(UIKit)
import UIKit

public typealias NavigationScreen = UIViewController
#else
/// Host stand-in that keeps coordinator tests independent of UIKit.
public typealias NavigationScreen = AnyObject
#endif

@MainActor
public protocol NavigationRouter: AnyObject {
    /// Replaces every screen at once, with the last one on top.
    func setStack(_ screens: [NavigationScreen])

    func push(_ screen: NavigationScreen)

    /// Returns to a screen below the top one by its index in the stack, discarding everything pushed on top of it.
    func pop(to index: Int)

    var onTopScreenChanged: ((Int) -> Void)? { get set }
}

public extension NavigationRouter {
    func setRoot(_ screen: NavigationScreen) {
        setStack([screen])
    }
}
