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
        navigation.pop(to: 0)

        // Then
        #expect(router.stackCount == 1)
    }

    @Test("Returning to an earlier screen discards every screen above it in one move")
    func popsToAnEarlierScreen() {
        // Given
        let router = FakeRouter()
        let navigation: NavigationRouter = router
        var reported: [Int] = []
        router.onTopScreenChanged = { reported.append($0) }

        for _ in 0..<4 { navigation.push(makeScreen()) }

        // When
        navigation.pop(to: 1)

        // Then
        #expect(router.stackCount == 2)
        #expect(reported == [1])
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

    func setStack(_ screens: [NavigationScreen]) {
        stack = screens
    }

    func push(_ screen: NavigationScreen) {
        stack.append(screen)
    }

    /// Reports the new top index the way `UINavigationController` does, for a requested pop as much as for a system Back.
    func pop(to index: Int) {
        guard stack.dropLast().indices.contains(index) else { return }
        stack.removeSubrange((index + 1)...)
        onTopScreenChanged?(index)
    }

    func simulateSystemBack() {
        pop(to: stack.count - 2)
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
