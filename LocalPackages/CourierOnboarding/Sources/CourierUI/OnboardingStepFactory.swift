#if canImport(UIKit)
import AppNavigation
import CourierDomain
import SwiftUI
import UIKit

/// Chooses the screen by the type of a step and never by its ID, so a new question needs no new app.
public struct OnboardingStepFactory: OnboardingScreenBuilding {
    private let parser: DecimalInputParser

    public init(locale: Locale) {
        parser = DecimalInputParser(locale: locale)
    }

    public func makeLoadingScreen() -> NavigationScreen {
        host(OnboardingLoadingView())
    }

    public func makeStepScreen(_ progress: FlowProgress, status: StepStatus, actions: StepActions) -> NavigationScreen {
        let step = progress.currentStep
        let answer = progress.currentAnswer
        let isFirst = progress.depth == 0
        switch step.content {
        case let .info(content):
            return host(InfoView(step: step, content: content, isFirst: isFirst) { actions.finish(nil) })
        case let .singleChoice(content):
            let model = ChoiceViewModel(content, answer: answer, onContinue: actions.finish)
            return host(ChoiceView(step: step, viewModel: model, status: status, isFirst: isFirst))
        case let .multiChoice(content):
            let model = ChoiceViewModel(content, answer: answer, onContinue: actions.finish)
            return host(ChoiceView(
                step: step,
                viewModel: model,
                status: status,
                isFirst: isFirst,
                change: change(step, content, actions)
            ))
        case let .input(content):
            let model = InputViewModel(content, answer: answer, parser: parser, onContinue: actions.finish)
            return host(InputView(step: step, viewModel: model, status: status, isFirst: isFirst))
        case let .summary(content):
            return host(SummaryView(
                step: step,
                note: content.note,
                review: FlowReview(progress),
                status: status,
                isFirst: isFirst,
                onSend: { actions.finish(nil) },
                onStartOver: { actions.navigate(.firstStep) }
            ))
        }
    }

    public func makeCompletionScreen(_ progress: FlowProgress, onPlanAgain: @escaping () -> Void) -> NavigationScreen {
        host(CompletionView(
            content: progress.flow.summary.completion,
            review: FlowReview(progress),
            onPlanAgain: onPlanAgain
        ))
    }

    public func makeUpdateScreen(onTryAgain: @escaping () -> Void) -> NavigationScreen {
        host(UpdateRequiredView(onTryAgain: onTryAgain))
    }

    private func change(_ step: FlowStep, _ content: MultiChoiceContent, _ actions: StepActions) -> ChoiceView.ChangeAction? {
        guard let title = content.changeButton, let choice = step.conditions.first?.step else { return nil }
        return ChoiceView.ChangeAction(title: title) { actions.navigate(.step(choice)) }
    }

    private func host(_ view: some View) -> NavigationScreen {
        let screen = UIHostingController(rootView: view)
        // The design shows Back as an icon alone; the system still reads it as "Back".
        screen.navigationItem.backButtonDisplayMode = .minimal
        return screen
    }
}
#endif
