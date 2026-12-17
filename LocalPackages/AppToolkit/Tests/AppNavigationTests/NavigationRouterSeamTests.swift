import AppNavigation
import Testing

@MainActor
@Suite("Navigation: the simulator-free seam")
struct NavigationRouterSeamTests {
    @Test("A stack can be driven through the protocol without a UIKit screen in sight")
    func drivesAStackWithoutUIKit() {
        // Given
        let router = FakeRouter()
        let navigation: NavigationRouter = router

        // When
        navigation.setRoot(makeScreen())
        navigation.push(makeScreen())

        // Then
        #expect(router.stackCount == 2)

        // When
        navigation.pop()

        // Then
        #expect(router.stackCount == 1)
    }

    @Test("Returning to the root discards every screen above it in one move")
    func popsToTheRoot() {
        // Given
        let router = FakeRouter()
        let navigation: NavigationRouter = router
        var reported: [Int] = []
        router.onTopScreenChanged = { reported.append($0) }

        navigation.setRoot(makeScreen())
        navigation.push(makeScreen())
        navigation.push(makeScreen())

        // When
        navigation.popToRoot()

        // Then
        #expect(router.stackCount == 1)
        #expect(reported == [0])
    }

    @Test("What comes back from a system Back is the index now on top, not the fact that a pop happened")
    func reportsTheTopScreenIndex() {
        // Given
        let router = FakeRouter()
        var reported: [Int] = []
        router.onTopScreenChanged = { reported.append($0) }

        router.setRoot(makeScreen())
        router.push(makeScreen())
        router.push(makeScreen())

        // When
        router.simulateSystemBack()
        router.simulateSystemBack()

        // Then
        #expect(reported == [1, 0])
    }
}

@MainActor
private final class FakeRouter: NavigationRouter {
    var onTopScreenChanged: ((Int) -> Void)?

    private var stack: [NavigationScreen] = []

    var stackCount: Int { stack.count }

    func setRoot(_ screen: NavigationScreen) {
        stack = [screen]
    }

    func push(_ screen: NavigationScreen) {
        stack.append(screen)
    }

    /// Reports the new top index the way `UINavigationController` does, for a requested pop as much as for a system Back.
    func pop() {
        guard stack.count > 1 else { return }
        stack.removeLast()
        onTopScreenChanged?(stack.count - 1)
    }

    func popToRoot() {
        guard stack.count > 1 else { return }
        stack.removeSubrange(1...)
        onTopScreenChanged?(0)
    }

    func simulateSystemBack() {
        pop()
    }
}

#if canImport(UIKit)
import UIKit

// Main-actor isolated because UIViewController's initializer is, up to the iOS 18 SDK.
@MainActor
private func makeScreen() -> NavigationScreen { UIViewController() }
#else
private final class HostScreen {}

@MainActor
private func makeScreen() -> NavigationScreen { HostScreen() }
#endif
