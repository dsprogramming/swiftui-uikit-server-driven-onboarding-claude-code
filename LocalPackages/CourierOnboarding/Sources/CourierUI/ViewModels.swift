import CourierDomain
import Foundation
import Observation

@MainActor
@Observable
public final class ChoiceViewModel<Option: Hashable & Sendable> {
    public private(set) var selected: Option?
    public let options: [Option]

    private let onContinue: (Option) -> Void

    public init(options: [Option], selected: Option?, onContinue: @escaping (Option) -> Void) {
        self.options = options
        self.selected = selected
        self.onContinue = onContinue
    }

    public func select(_ option: Option) {
        selected = option
    }

    public func continueTapped() {
        guard let selected else { return }
        onContinue(selected)
    }
}

@MainActor
@Observable
public final class EquipmentReadinessViewModel {
    public let transportMode: TransportMode
    public let requiredItems: [EquipmentItem]
    public private(set) var confirmedItems: Set<EquipmentItem>

    private let configuration: EquipmentConfiguration
    private let onContinue: (EquipmentReadiness) -> Void

    public init(
        transportMode: TransportMode,
        prefilled: EquipmentReadiness?,
        configuration: EquipmentConfiguration,
        onContinue: @escaping (EquipmentReadiness) -> Void
    ) {
        self.transportMode = transportMode
        requiredItems = configuration.items(for: transportMode)
        confirmedItems = prefilled?.transportMode == transportMode ? prefilled?.confirmedItems ?? [] : []
        self.configuration = configuration
        self.onContinue = onContinue
    }

    public var isComplete: Bool {
        confirmedItems == Set(requiredItems)
    }

    public func isConfirmed(_ item: EquipmentItem) -> Bool {
        confirmedItems.contains(item)
    }

    public func toggle(_ item: EquipmentItem) {
        if confirmedItems.contains(item) {
            confirmedItems.remove(item)
        } else {
            confirmedItems.insert(item)
        }
    }

    public func continueTapped() {
        guard let readiness = EquipmentReadiness(
            transportMode: transportMode,
            confirmedItems: confirmedItems,
            configuration: configuration
        ) else { return }
        onContinue(readiness)
    }
}

@MainActor
@Observable
public final class WeeklyHoursViewModel {
    public var input: String
    public private(set) var error: WeeklyHoursError?

    private let bounds: WeeklyHoursBounds
    private let parser: WeeklyHoursParser
    private let onContinue: (WeeklyHours) -> Void

    public init(
        prefilled: WeeklyHours?,
        bounds: WeeklyHoursBounds,
        parser: WeeklyHoursParser,
        onContinue: @escaping (WeeklyHours) -> Void
    ) {
        input = prefilled.map { NSDecimalNumber(decimal: $0.value).stringValue } ?? ""
        self.bounds = bounds
        self.parser = parser
        self.onContinue = onContinue
    }

    public func inputChanged(_ value: String) {
        input = value
        error = nil
    }

    public func continueTapped() {
        do {
            onContinue(try parser.parse(input, bounds: bounds))
        } catch {
            self.error = error
        }
    }
}

extension WeeklyHoursError {
    var message: String {
        switch self {
        case .empty: "Enter the number of hours you want to deliver each week."
        case .notANumber: "Use a number such as 20 or 12.5."
        case let .outOfBounds(bounds):
            "Choose between \(bounds.minimum.plainText) and \(bounds.maximum.plainText) hours per week."
        }
    }
}

extension Decimal {
    var plainText: String {
        NSDecimalNumber(decimal: self).stringValue
    }
}
