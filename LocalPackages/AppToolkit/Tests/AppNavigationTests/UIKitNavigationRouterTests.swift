#if canImport(UIKit)
import AppNavigation
import Testing
import UIKit

/// Covers the real `UINavigationController` adapter rather than the seam.
/// The fake in `NavigationRouterSeamTests` cannot stand in for it: a delegate that is never installed, an observer
/// released at the end of `init`, or an index taken from the wrong stack would all pass there and surface only in the
/// end-to-end suite, two minutes and a simulator later.
@MainActor
@Suite("Navigation: the UIKit adapter")
struct UIKitNavigationRouterTests {
    @Test("Setting a root replaces the stack instead of growing it")
    func setRootReplacesTheStack() {
        // Given
        let navigation = UINavigationController()
        let router = UIKitNavigationRouter(navigationController: navigation)
        let first = UIViewController()
        let second = UIViewController()

        // When
        router.setRoot(first)
        router.setRoot(second)

        // Then
        #expect(navigation.viewControllers == [second])
    }

    @Test("A whole stack can be installed at once, with the last screen on top")
    func setStackInstallsEveryScreen() {
        // Given
        let navigation = UINavigationController()
        let router = UIKitNavigationRouter(navigationController: navigation)
        let screens = [UIViewController(), UIViewController()]
        router.setRoot(UIViewController())

        // When
        router.setStack(screens)

        // Then
        #expect(navigation.viewControllers == screens)
    }

    @Test("Pushing adds a screen to the real navigation stack")
    func pushGrowsTheStack() {
        // Given
        let navigation = UINavigationController()
        let router = UIKitNavigationRouter(navigationController: navigation)
        let root = UIViewController()
        let pushed = UIViewController()

        // When
        router.setRoot(root)
        router.push(pushed)

        // Then
        #expect(navigation.viewControllers == [root, pushed])
    }

    /// This one asserts the call rather than the resulting stack.
    /// An animated pop leaves the stack untouched while the controller is outside a running application, so there is no state to observe here.
    /// That the stack really collapses is covered by the end-to-end scenarios that start over and change the transport.
    @Test("Returning to an earlier screen asks the navigation controller to pop to it, animated")
    func popAsksTheNavigationController() {
        // Given
        let navigation = RecordingNavigationController()
        let router = UIKitNavigationRouter(navigationController: navigation)
        let screens = [UIViewController(), UIViewController(), UIViewController()]
        navigation.setViewControllers(screens, animated: false)

        // When
        router.pop(to: 1)
        router.pop(to: 0)

        // Then
        #expect(navigation.popRequests.map(\.screen) == [screens[1], screens[0]])
        #expect(navigation.popRequests.map(\.animated) == [true, true])
    }

    @Test("The screen on top, or one outside the stack, is nothing to return to", arguments: [-1, 2, 3])
    func ignoresAnIndexThatIsNotBelowTheTop(index: Int) {
        // Given
        let navigation = RecordingNavigationController()
        let router = UIKitNavigationRouter(navigationController: navigation)
        navigation.setViewControllers([UIViewController(), UIViewController(), UIViewController()], animated: false)

        // When
        router.pop(to: index)

        // Then
        #expect(navigation.popRequests.isEmpty)
    }

    /// `UINavigationController.delegate` is weak, so an observer the router does not own would be gone already.
    @Test("The router installs a navigation delegate that outlives initialization")
    func installsADelegateThatOutlivesInitialization() {
        // Given
        let navigation = UINavigationController()

        // When
        let router = UIKitNavigationRouter(navigationController: navigation)
        router.setRoot(UIViewController())

        // Then
        #expect(navigation.delegate != nil)
    }

    @Test("A shown screen is reported by its index in the stack")
    func reportsTheIndexOfTheShownScreen() throws {
        // Given
        let navigation = UINavigationController()
        let router = UIKitNavigationRouter(navigationController: navigation)
        var reported: [Int] = []
        router.onTopScreenChanged = { reported.append($0) }

        let root = UIViewController()
        let middle = UIViewController()
        let top = UIViewController()
        navigation.setViewControllers([root, middle, top], animated: false)

        let delegate = try #require(navigation.delegate)

        // When
        delegate.navigationController?(navigation, didShow: middle, animated: false)
        delegate.navigationController?(navigation, didShow: root, animated: false)

        // Then
        #expect(reported == [1, 0])
    }

    @Test("A screen outside the stack reports nothing")
    func ignoresAScreenThatIsNotOnTheStack() throws {
        // Given
        let navigation = UINavigationController()
        let router = UIKitNavigationRouter(navigationController: navigation)
        var reported: [Int] = []
        router.onTopScreenChanged = { reported.append($0) }

        router.setRoot(UIViewController())
        let delegate = try #require(navigation.delegate)

        // When
        delegate.navigationController?(navigation, didShow: UIViewController(), animated: false)

        // Then
        #expect(reported.isEmpty)
    }
}

/// Records what the adapter asks of UIKit where UIKit itself declines to act outside a running application.
private final class RecordingNavigationController: UINavigationController {
    private(set) var popRequests: [(screen: UIViewController, animated: Bool)] = []

    override func popToViewController(_ viewController: UIViewController, animated: Bool) -> [UIViewController]? {
        popRequests.append((viewController, animated))
        return nil
    }
}
#endif
