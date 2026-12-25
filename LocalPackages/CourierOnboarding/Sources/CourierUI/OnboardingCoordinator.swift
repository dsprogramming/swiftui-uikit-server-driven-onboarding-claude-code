import AppNavigation
import CourierDomain

public typealias OnboardingScreenBuilder = @MainActor (
    _ step: OnboardingStep,
    _ session: OnboardingSession,
    _ config: OnboardingConfig,
    _ onFinish: @escaping (StepOutput) -> Void,
    _ onNavigate: @escaping (OnboardingNavigationRequest) -> Void
) -> NavigationScreen

public typealias OnboardingLoadingScreenBuilder = @MainActor () -> NavigationScreen

public typealias OnboardingCompletionScreenBuilder = @MainActor (
    _ session: OnboardingSession,
    _ config: OnboardingConfig,
    _ onPlanAgain: @escaping () -> Void
) -> NavigationScreen

@MainActor
public final class OnboardingCoordinator: Coordinator {
    private struct ScreenID: Equatable { let value: Int }
    private struct LoadID: Equatable { let value: Int }

    private let router: any NavigationRouter
    private let loadOnboarding: LoadOnboardingUseCase
    private let makeLoadingScreen: OnboardingLoadingScreenBuilder
    private let makeScreen: OnboardingScreenBuilder
    private let makeCompletionScreen: OnboardingCompletionScreenBuilder
    private let onFinish: (OnboardingSession) -> Void

    private var flow: OnboardingFlow?
    private var config: OnboardingConfig?
    private var screenStack: [ScreenID] = []
    private var activeScreenID: ScreenID?
    private var activeLoadID: LoadID?
    private var screensBuilt = 0
    private var loadsStarted = 0
    private var loadTask: Task<Void, Never>?

    public init(
        router: any NavigationRouter,
        loadOnboarding: LoadOnboardingUseCase,
        makeLoadingScreen: @escaping OnboardingLoadingScreenBuilder,
        makeScreen: @escaping OnboardingScreenBuilder,
        makeCompletionScreen: @escaping OnboardingCompletionScreenBuilder,
        onFinish: @escaping (OnboardingSession) -> Void
    ) {
        self.router = router
        self.loadOnboarding = loadOnboarding
        self.makeLoadingScreen = makeLoadingScreen
        self.makeScreen = makeScreen
        self.makeCompletionScreen = makeCompletionScreen
        self.onFinish = onFinish
    }

    public func start() {
        router.onTopScreenChanged = { [weak self] index in self?.topScreenChanged(to: index) }
        beginLoading()
    }

    public func stop() {
        loadTask?.cancel()
        loadTask = nil
        activeLoadID = nil
        activeScreenID = nil
        router.onTopScreenChanged = nil
    }

    private func beginLoading() {
        loadTask?.cancel()
        loadsStarted += 1
        let loadID = LoadID(value: loadsStarted)
        activeLoadID = loadID
        activeScreenID = nil
        flow = nil
        config = nil
        screenStack = []
        router.setRoot(makeLoadingScreen())
        loadTask = Task { [weak self] in await self?.loadAndPresent(loadID: loadID) }
    }

    private func loadAndPresent(loadID: LoadID) async {
        let definition = await loadOnboarding()
        guard !Task.isCancelled, activeLoadID == loadID else { return }
        flow = OnboardingFlow(definition.flow)
        config = definition.config
        activeLoadID = nil
        guard let presentation = currentScreen() else { return }
        screenStack = [presentation.id]
        activeScreenID = presentation.id
        router.setRoot(presentation.screen)
    }

    private func stepFinished(_ output: StepOutput, from screenID: ScreenID) {
        guard activeScreenID == screenID, var flow else { return }
        activeScreenID = nil
        let next = flow.advance(with: output)
        self.flow = flow
        guard next != nil else {
            // The screen goes up before the owner hears about it, so an owner that stops this coordinator
            // in response leaves a completion screen whose action is already inert, rather than one installed afterwards.
            presentCompletion()
            onFinish(flow.session)
            return
        }
        guard let presentation = currentScreen() else { return }
        screenStack.append(presentation.id)
        activeScreenID = presentation.id
        router.push(presentation.screen)
    }

    /// Replaces the whole stack with the completion screen, so Back cannot reopen a step whose answers are committed.
    /// The emptied `screenStack` also makes any index the router reports for the new root a no-op.
    private func presentCompletion() {
        guard let flow, let config else { return }
        let screenID = makeScreenID()
        screenStack = []
        activeScreenID = screenID
        router.setRoot(makeCompletionScreen(flow.session, config) { [weak self] in
            self?.planAgain(from: screenID)
        })
    }

    /// Starts a new plan from the definition already loaded, with every answer discarded.
    private func planAgain(from screenID: ScreenID) {
        guard activeScreenID == screenID, flow != nil else { return }
        flow?.restart()
        guard let presentation = currentScreen() else { return }
        screenStack = [presentation.id]
        activeScreenID = presentation.id
        router.setRoot(presentation.screen)
    }

    /// Performs a backward move a screen asked for.
    /// The visible index reported afterwards rewinds the path of the flow, so a requested pop and a system Back converge on one path.
    private func navigationRequested(_ request: OnboardingNavigationRequest, from screenID: ScreenID) {
        guard activeScreenID == screenID, screenStack.count > 1 else { return }
        switch request {
        case .previousStep: router.pop()
        case .firstStep: router.popToRoot()
        }
    }

    private func topScreenChanged(to index: Int) {
        guard let flow, index < flow.depth, screenStack.indices.contains(index) else { return }
        self.flow?.rewind(to: index)
        screenStack.removeSubrange((index + 1)...)
        activeScreenID = screenStack[index]
    }

    private func currentScreen() -> (screen: NavigationScreen, id: ScreenID)? {
        guard let flow, let config else { return nil }
        let screenID = makeScreenID()
        let screen = makeScreen(flow.currentStep, flow.session, config) { [weak self] output in
            self?.stepFinished(output, from: screenID)
        } _: { [weak self] request in
            self?.navigationRequested(request, from: screenID)
        }
        return (screen, screenID)
    }

    private func makeScreenID() -> ScreenID {
        defer { screensBuilt += 1 }
        return ScreenID(value: screensBuilt)
    }
}
