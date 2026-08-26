public struct OnboardingStepID: Hashable, Sendable {
    public let rawValue: String

    public init(_ rawValue: String) {
        self.rawValue = rawValue
    }
}

public struct OnboardingStep: Equatable, Sendable {
    public let id: OnboardingStepID
    public let kind: Kind

    public init(id: OnboardingStepID, kind: Kind) {
        self.id = id
        self.kind = kind
    }

    public enum Kind: Equatable, Sendable {
        case welcome
        case transportMode(options: [TransportMode])
        case equipmentReadiness
        case serviceArea(options: [ServiceArea])
        case weeklyHours
        case capacitySummary
    }
}

public enum SessionKey: String, CaseIterable, Sendable {
    case transportMode
    case equipmentReadiness
    case serviceArea
    case weeklyHours
}

public extension OnboardingStep.Kind {
    var produces: Set<SessionKey> {
        switch self {
        case .transportMode: [.transportMode]
        case .equipmentReadiness: [.equipmentReadiness]
        case .serviceArea: [.serviceArea]
        case .weeklyHours: [.weeklyHours]
        case .welcome, .capacitySummary: []
        }
    }

    var requires: Set<SessionKey> {
        switch self {
        case .equipmentReadiness: [.transportMode]
        case .capacitySummary: Set(SessionKey.allCases)
        case .welcome, .transportMode, .serviceArea, .weeklyHours: []
        }
    }
}

public enum StepOutput: Hashable, Sendable {
    case transportMode(TransportMode)
    case equipmentReadiness(EquipmentReadiness)
    case serviceArea(ServiceArea)
    case weeklyHours(WeeklyHours)
    case acknowledged
}

public struct OnboardingSession: Equatable, Sendable {
    public var transportMode: TransportMode?
    public var equipmentReadiness: EquipmentReadiness?
    public var serviceArea: ServiceArea?
    public var weeklyHours: WeeklyHours?

    public init() {}

    public mutating func apply(_ output: StepOutput) {
        switch output {
        case let .transportMode(value):
            if transportMode != value { equipmentReadiness = nil }
            transportMode = value
        case let .equipmentReadiness(value): equipmentReadiness = value
        case let .serviceArea(value): serviceArea = value
        case let .weeklyHours(value): weeklyHours = value
        case .acknowledged: break
        }
    }
}

public struct CapacityInput: Equatable, Sendable {
    public let transportMode: TransportMode
    public let serviceArea: ServiceArea
    public let weeklyHours: WeeklyHours

    public init(transportMode: TransportMode, serviceArea: ServiceArea, weeklyHours: WeeklyHours) {
        self.transportMode = transportMode
        self.serviceArea = serviceArea
        self.weeklyHours = weeklyHours
    }

    public init?(_ session: OnboardingSession) {
        guard let transportMode = session.transportMode,
              let serviceArea = session.serviceArea,
              let weeklyHours = session.weeklyHours else { return nil }
        self.init(transportMode: transportMode, serviceArea: serviceArea, weeklyHours: weeklyHours)
    }
}

public enum FlowWarning: Equatable, Sendable {
    case droppedUnknownStep(id: OnboardingStepID, type: String)
}

public struct ValidatedFlow: Equatable, Sendable {
    public let steps: [OnboardingStep]
    public let warnings: [FlowWarning]

    init(steps: [OnboardingStep], warnings: [FlowWarning] = []) {
        self.steps = steps
        self.warnings = warnings
    }

    public func prependingWarnings(_ additional: [FlowWarning]) -> Self {
        Self(steps: steps, warnings: additional + warnings)
    }
}

public enum FlowValidationError: Error, Equatable, Sendable {
    case emptyFlow
    case unexpectedStepCount(expected: Int, actual: Int)
    case duplicateStepID(OnboardingStepID)
    case duplicateStepKind(stepID: OnboardingStepID)
    case welcomeMustBeFirst
    case summaryMustBeLast
    case unsatisfiedRequirement(stepID: OnboardingStepID, missing: Set<SessionKey>)
}

public struct OnboardingFlowValidator: Sendable {
    public init() {}

    public func validate(_ steps: [OnboardingStep]) throws(FlowValidationError) -> ValidatedFlow {
        guard !steps.isEmpty else { throw .emptyFlow }
        guard steps.count == StepKindID.allCases.count else {
            throw .unexpectedStepCount(expected: StepKindID.allCases.count, actual: steps.count)
        }

        var stepIDs: Set<OnboardingStepID> = []
        var kinds: Set<StepKindID> = []
        for step in steps {
            guard stepIDs.insert(step.id).inserted else { throw .duplicateStepID(step.id) }
            guard kinds.insert(step.kind.validationID).inserted else { throw .duplicateStepKind(stepID: step.id) }
        }

        guard steps.first?.kind.validationID == .welcome else { throw .welcomeMustBeFirst }
        guard steps.last?.kind.validationID == .capacitySummary else { throw .summaryMustBeLast }

        var available: Set<SessionKey> = []
        for step in steps {
            let missing = step.kind.requires.subtracting(available)
            guard missing.isEmpty else { throw .unsatisfiedRequirement(stepID: step.id, missing: missing) }
            available.formUnion(step.kind.produces)
        }
        return ValidatedFlow(steps: steps)
    }
}

private enum StepKindID: CaseIterable, Hashable {
    case welcome
    case transportMode
    case equipmentReadiness
    case serviceArea
    case weeklyHours
    case capacitySummary
}

private extension OnboardingStep.Kind {
    var validationID: StepKindID {
        switch self {
        case .welcome: .welcome
        case .transportMode: .transportMode
        case .equipmentReadiness: .equipmentReadiness
        case .serviceArea: .serviceArea
        case .weeklyHours: .weeklyHours
        case .capacitySummary: .capacitySummary
        }
    }
}

public struct OnboardingFlow: Sendable {
    public let steps: [OnboardingStep]
    public private(set) var cursor = 0
    public private(set) var session = OnboardingSession()

    public var currentStep: OnboardingStep { steps[cursor] }

    public init(_ flow: ValidatedFlow) {
        steps = flow.steps
    }

    public mutating func advance(with output: StepOutput) -> OnboardingStep? {
        session.apply(output)
        guard cursor + 1 < steps.count else { return nil }
        cursor += 1
        return steps[cursor]
    }

    public mutating func rewind(to index: Int) {
        cursor = min(max(0, index), steps.count - 1)
    }
}

public struct OnboardingDefinition: Equatable, Sendable {
    public let flow: ValidatedFlow
    public let config: OnboardingConfig

    public init(flow: ValidatedFlow, config: OnboardingConfig) {
        self.flow = flow
        self.config = config
    }
}
