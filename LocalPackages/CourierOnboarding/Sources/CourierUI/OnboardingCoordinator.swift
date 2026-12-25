import AppNavigation
import CourierDomain

@MainActor
public final class OnboardingCoordinator: Coordinator {
    private struct ScreenID: Equatable { let value: Int }
    private struct LoadID: Equatable { let value: Int }

    private let router: any NavigationRouter
    private let loadOnboarding: LoadOnboardingUseCase
    private let screens: any OnboardingScreenBuilding
    private let onFinish: (FlowProgress) -> Void

    private var progress: FlowProgress?
    private var screenStack: [ScreenID] = []
    private var activeScreenID: ScreenID?
    private var activeLoadID: LoadID?
    private var screensBuilt = 0
    private var loadsStarted = 0
    private var loadTask: Task<Void, Never>?

    public init(
        router: any NavigationRouter,
        loadOnboarding: LoadOnboardingUseCase,
        screens: any OnboardingScreenBuilding,
        onFinish: @escaping (FlowProgress) -> Void
    ) {
        self.router = router
        self.loadOnboarding = loadOnboarding
        self.screens = screens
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
        progress = nil
        screenStack = []
        router.setRoot(screens.makeLoadingScreen())
        loadTask = Task { [weak self] in await self?.loadAndPresent(loadID: loadID) }
    }

    private func loadAndPresent(loadID: LoadID) async {
        let loaded = await loadOnboarding()
        guard !Task.isCancelled, activeLoadID == loadID else { return }
        activeLoadID = nil
        switch loaded {
        case let .ready(flow): presentFirstStep(of: FlowProgress(flow))
        case .updateRequired: presentUpdate()
        }
    }

    private func presentFirstStep(of progress: FlowProgress) {
        self.progress = progress
        let screenID = makeScreenID()
        screenStack = [screenID]
        activeScreenID = screenID
        router.setRoot(makeStepScreen(progress, id: screenID))
    }

    private func presentUpdate() {
        let screenID = makeScreenID()
        activeScreenID = screenID
        router.setRoot(screens.makeUpdateScreen { [weak self] in
            guard let self, activeScreenID == screenID else { return }
            beginLoading()
        })
    }

    private func stepFinished(_ answer: StepAnswer?, from screenID: ScreenID) {
        guard activeScreenID == screenID, var progress else { return }
        let next = progress.advance(with: answer)
        self.progress = progress
        guard next != nil else {
            // The screen goes up before the owner hears about it, so an owner that stops this coordinator
            // in response leaves a completion screen whose action is already inert, rather than one installed afterwards.
            presentCompletion(of: progress)
            onFinish(progress)
            return
        }
        let nextID = makeScreenID()
        screenStack.append(nextID)
        activeScreenID = nextID
        router.push(makeStepScreen(progress, id: nextID))
    }

    /// Replaces the whole stack with the completion screen, so Back cannot reopen a step whose answers are committed.
    /// The emptied `screenStack` also makes any index the router reports for the new root a no-op.
    private func presentCompletion(of progress: FlowProgress) {
        let screenID = makeScreenID()
        screenStack = []
        activeScreenID = screenID
        router.setRoot(screens.makeCompletionScreen(progress) { [weak self] in
            self?.planAgain(from: screenID)
        })
    }

    /// Starts a new plan from the flow already loaded, with every answer discarded.
    private func planAgain(from screenID: ScreenID) {
        guard activeScreenID == screenID, var progress else { return }
        progress.restart()
        presentFirstStep(of: progress)
    }

    /// Performs a backward move a screen asked for.
    /// The visible index reported afterwards rewinds the flow, so a requested move and a system Back converge on one path.
    private func navigationRequested(_ request: OnboardingNavigationRequest, from screenID: ScreenID) {
        guard activeScreenID == screenID, let progress, progress.depth > 0 else { return }
        switch request {
        case let .step(id): progress.depth(of: id).map(router.pop(to:))
        case .firstStep: router.pop(to: 0)
        }
    }

    private func topScreenChanged(to index: Int) {
        guard let progress, index < progress.depth, screenStack.indices.contains(index) else { return }
        self.progress?.rewind(to: index)
        screenStack.removeSubrange((index + 1)...)
        activeScreenID = screenStack[index]
    }

    private func makeStepScreen(_ progress: FlowProgress, id screenID: ScreenID) -> NavigationScreen {
        screens.makeStepScreen(progress, actions: StepActions(
            finish: { [weak self] answer in self?.stepFinished(answer, from: screenID) },
            navigate: { [weak self] request in self?.navigationRequested(request, from: screenID) }
        ))
    }

    private func makeScreenID() -> ScreenID {
        defer { screensBuilt += 1 }
        return ScreenID(value: screensBuilt)
    }
}
