import CourierDomain

enum BuiltInDefinition {
    static let steps: [OnboardingStep] = [
        OnboardingStep(id: OnboardingStepID("welcome"), kind: .welcome),
        OnboardingStep(id: OnboardingStepID("transport"), kind: .transportMode(options: TransportMode.allCases)),
        OnboardingStep(id: OnboardingStepID("equipment"), kind: .equipmentReadiness),
        OnboardingStep(id: OnboardingStepID("area"), kind: .serviceArea(options: ServiceArea.allCases)),
        OnboardingStep(id: OnboardingStepID("availability"), kind: .weeklyHours),
        OnboardingStep(id: OnboardingStepID("plan"), kind: .capacitySummary)
    ]

    static let value: OnboardingDefinition = {
        guard let equipment = EquipmentConfiguration(requirements: [
            .bicycle: [.insulatedDeliveryBag, .phoneMount, .protectiveHelmet, .reflectiveGear],
            .scooter: [.insulatedDeliveryBag, .phoneMount, .protectiveHelmet],
            .car: [.insulatedDeliveryBag, .phoneMount, .vehicleDocuments]
        ]),
        let capacity = CapacityConfiguration(
            baseStopsPerHour: 2.4,
            transportMultipliers: [.bicycle: 0.85, .scooter: 1.05, .car: 1.15],
            areaMultipliers: [.cityCenter: 1.2, .residential: 0.9, .mixed: 1]
        ) else { preconditionFailure("Invalid built-in capacity configuration") }
        do {
            return OnboardingDefinition(
                flow: try OnboardingFlowValidator().validate(steps),
                config: OnboardingConfig(
                    weeklyHoursBounds: .standard,
                    equipment: equipment,
                    capacity: capacity
                )
            )
        } catch {
            preconditionFailure("Invalid built-in flow: \(error)")
        }
    }()
}
