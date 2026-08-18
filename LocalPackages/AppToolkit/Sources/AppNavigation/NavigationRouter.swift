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
    func pop()

    var onTopScreenChanged: ((Int) -> Void)? { get set }
}
