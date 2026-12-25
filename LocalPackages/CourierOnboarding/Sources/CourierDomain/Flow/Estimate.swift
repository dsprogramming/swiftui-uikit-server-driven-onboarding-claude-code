import Foundation

/// A multiplication the flow describes, so the app does not have to know what is estimated.
public struct Estimate: Equatable, Sendable {
    public struct Unit: Equatable, Sendable {
        public let one: String
        public let other: String

        public init(one: String, other: String) {
            self.one = one
            self.other = other
        }
    }

    public struct Factor: Equatable, Sendable {
        public let step: OnboardingStepID
        /// The multiplier of every option of a choice; an input has none, because its answer is the multiplier.
        public let multipliers: [OptionID: Decimal]?

        public init(step: OnboardingStepID, multipliers: [OptionID: Decimal]? = nil) {
            self.step = step
            self.multipliers = multipliers
        }

        func value(for answer: StepAnswer?) -> Decimal? {
            switch answer {
            case let .decimal(number): number
            case let .option(option): multipliers?[option]
            case .options, nil: nil
            }
        }
    }

    public let caption: String
    public let unit: Unit
    public let base: Decimal
    public let factors: [Factor]

    public init(caption: String, unit: Unit, base: Decimal, factors: [Factor]) {
        self.caption = caption
        self.unit = unit
        self.base = base
        self.factors = factors
    }
}
