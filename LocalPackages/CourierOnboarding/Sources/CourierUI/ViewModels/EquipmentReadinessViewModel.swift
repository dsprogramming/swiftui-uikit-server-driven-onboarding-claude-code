import CourierDomain
import Observation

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
