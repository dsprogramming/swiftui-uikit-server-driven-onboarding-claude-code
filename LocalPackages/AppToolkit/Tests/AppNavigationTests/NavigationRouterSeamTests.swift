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

    func pop() {
        guard stack.count > 1 else { return }
        stack.removeLast()
    }

    func simulateSystemBack() {
        pop()
        onTopScreenChanged?(stack.count - 1)
    }
}

#if canImport(UIKit)
import UIKit

private func makeScreen() -> NavigationScreen { UIViewController() }
#else
private final class HostScreen {}

private func makeScreen() -> NavigationScreen { HostScreen() }
#endif
