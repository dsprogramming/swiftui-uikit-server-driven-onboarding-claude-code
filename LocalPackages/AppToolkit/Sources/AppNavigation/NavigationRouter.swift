#if canImport(UIKit)
import UIKit

public typealias NavigationScreen = UIViewController
#else
/// Host stand-in that keeps coordinator tests independent of UIKit.
public typealias NavigationScreen = AnyObject
#endif

@MainActor
public protocol NavigationRouter: AnyObject {
    func setRoot(_ screen: NavigationScreen)

    func push(_ screen: NavigationScreen)

    /// Returns to the previous screen.
    func pop()

    /// Returns to the first screen, discarding everything pushed on top of it.
    func popToRoot()

    var onTopScreenChanged: ((Int) -> Void)? { get set }
}
