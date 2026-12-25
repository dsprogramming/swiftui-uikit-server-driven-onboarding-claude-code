import AppNavigation
import CourierDomain

@MainActor
public final class OnboardingCoordinator: Coordinator {
    private struct ScreenID: Equatable { let value: Int }
    private struct LoadID: Equatable { let value: Int }

    private struct StepScreen {
        let id: ScreenID
        let status: StepStatus
    }

    private let router: any NavigationRouter
    private let loadOnboarding: LoadOnboardingUseCase
    private let planSender: any PlanSending
    private let screens: any OnboardingScreenBuilding
    private let onFinish: (FlowProgress) -> Void

    private var progress: FlowProgress?
    /// The screens of the steps, in the order of the navigation stack.
    private var screenStack: [StepScreen] = []
    private var activeScreenID: ScreenID?
    private var activeLoadID: LoadID?
    private var screensBuilt = 0
    private var loadsStarted = 0
    private var loadTask: Task<Void, Never>?
    private var sendTask: Task<Void, Never>?
    /// The last plan that was not accepted yet, so sending it once more repeats its ID.
    private var unsettledPlan: PlanSubmission?

    public init(
        router: any NavigationRouter,
        loadOnboarding: LoadOnboardingUseCase,
        planSender: any PlanSending,
        screens: any OnboardingScreenBuilding,
        onFinish: @escaping (FlowProgress) -> Void
    ) {
        self.router = router
        self.loadOnboarding = loadOnboarding
        self.planSender = planSender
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
        cancelSending()
        activeLoadID = nil
        activeScreenID = nil
        router.onTopScreenChanged = nil
    }

    // MARK: - Loading

    /// - Parameter earlier: A plan made with a flow that is out of date, whose answers go on in the new one.
    private func beginLoading(continuing earlier: FlowProgress? = nil) {
        loadTask?.cancel()
        cancelSending()
        loadsStarted += 1
        let loadID = LoadID(value: loadsStarted)
        activeLoadID = loadID
        activeScreenID = nil
        progress = nil
        screenStack = []
        router.setRoot(screens.makeLoadingScreen())
        loadTask = Task { [weak self] in await self?.loadAndPresent(loadID: loadID, continuing: earlier) }
    }

    private func loadAndPresent(loadID: LoadID, continuing earlier: FlowProgress?) async {
        let loaded = await loadOnboarding()
        guard !Task.isCancelled, activeLoadID == loadID else { return }
        activeLoadID = nil
        switch loaded {
        case let .ready(flow):
            if let earlier {
                present(FlowProgress(flow, continuing: earlier), status: .flowChanged)
            } else {
                present(FlowProgress(flow))
            }
        case .updateRequired:
            presentUpdate(continuing: earlier)
        }
    }

    private func presentUpdate(continuing earlier: FlowProgress?) {
        let screenID = makeScreenID()
        activeScreenID = screenID
        router.setRoot(screens.makeUpdateScreen { [weak self] in
            guard let self, activeScreenID == screenID else { return }
            beginLoading(continuing: earlier)
        })
    }

    // MARK: - Going through the steps

    /// Installs the current step together with every step Back can return to.
    private func present(_ progress: FlowProgress, status: StepStatus.Value = .normal) {
        self.progress = progress
        screenStack = []
        router.setStack((0...progress.depth).map { depth in
            var earlier = progress
            earlier.rewind(to: depth)
            return makeStepScreen(earlier, status: depth == progress.depth ? status : .normal)
        })
    }

    private func stepFinished(_ answer: StepAnswer?, from screenID: ScreenID) {
        guard activeScreenID == screenID, sendTask == nil, var progress else { return }
        let next = progress.advance(with: answer)
        self.progress = progress
        guard next != nil else {
            send(progress)
            return
        }
        screenStack.last?.status.value = .normal
        router.push(makeStepScreen(progress))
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
        cancelSending()
        self.progress?.rewind(to: index)
        screenStack.removeSubrange((index + 1)...)
        activeScreenID = screenStack[index].id
    }

    // MARK: - Sending the plan

    /// The summary stays until there is an answer, because after Send plan a person has to know whether it was sent.
    private func send(_ progress: FlowProgress) {
        let plan = PlanSubmission(progress, retrying: unsettledPlan)
        unsettledPlan = plan
        screenStack.last?.status.value = .sending
        sendTask = Task { [weak self, planSender] in
            let result = await planSender.send(plan)
            // Whoever cancels the task has already moved the courier somewhere else.
            guard !Task.isCancelled else { return }
            self?.sendingEnded(with: result, of: progress)
        }
    }

    private func sendingEnded(with result: PlanResult, of progress: FlowProgress) {
        sendTask = nil
        switch result {
        case .accepted:
            unsettledPlan = nil
            // The screen goes up before the owner hears about it, so an owner that stops this coordinator
            // in response leaves a completion screen whose action is already inert, rather than one installed afterwards.
            presentCompletion(of: progress)
            onFinish(progress)
        case let .rejected(step):
            // Without a screen for the step, the person can do nothing about it but try again.
            guard let index = progress.depth(of: step), screenStack.indices.contains(index) else {
                screenStack.last?.status.value = .notSent
                return
            }
            screenStack.last?.status.value = .normal
            screenStack[index].status.value = .rejected
            router.pop(to: index)
        case .flowOutOfDate:
            beginLoading(continuing: progress)
        case .failed:
            screenStack.last?.status.value = .notSent
        }
    }

    private func cancelSending() {
        sendTask?.cancel()
        sendTask = nil
    }

    // MARK: - After the plan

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
        present(progress)
    }

    // MARK: - Screens

    /// Builds the screen of the current step and puts it on top of `screenStack`; the caller hands it to the router.
    private func makeStepScreen(_ progress: FlowProgress, status: StepStatus.Value = .normal) -> NavigationScreen {
        let step = StepScreen(id: makeScreenID(), status: StepStatus(status))
        screenStack.append(step)
        activeScreenID = step.id
        return screens.makeStepScreen(progress, status: step.status, actions: StepActions(
            finish: { [weak self] answer in self?.stepFinished(answer, from: step.id) },
            navigate: { [weak self] request in self?.navigationRequested(request, from: step.id) }
        ))
    }

    private func makeScreenID() -> ScreenID {
        defer { screensBuilt += 1 }
        return ScreenID(value: screensBuilt)
    }
}
