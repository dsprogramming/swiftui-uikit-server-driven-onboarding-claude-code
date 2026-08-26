import CourierDomain

struct FlowMapper {
    func map(_ dto: FlowDTO) throws -> (steps: [OnboardingStep], warnings: [FlowWarning]) {
        guard dto.version == Contract.supportedVersion else {
            throw DataValidationError.unsupportedVersion(dto.version)
        }

        var steps: [OnboardingStep] = []
        var warnings: [FlowWarning] = []
        for value in dto.steps {
            let id = OnboardingStepID(value.id)
            guard let kind = kind(for: value) else {
                warnings.append(.droppedUnknownStep(id: id, type: value.type))
                continue
            }
            steps.append(OnboardingStep(id: id, kind: kind))
        }
        return (steps, warnings)
    }

    private func kind(for dto: StepDTO) -> OnboardingStep.Kind? {
        switch dto.type {
        case "welcome": return .welcome
        case "equipment_readiness": return .equipmentReadiness
        case "weekly_hours": return .weeklyHours
        case "capacity_summary": return .capacitySummary
        case "transport_mode":
            let values = unique(dto.options?.compactMap(TransportMode.init(serverID:)) ?? [])
            return values.isEmpty ? nil : .transportMode(options: values)
        case "service_area":
            let values = unique(dto.options?.compactMap(ServiceArea.init(serverID:)) ?? [])
            return values.isEmpty ? nil : .serviceArea(options: values)
        default: return nil
        }
    }

    private func unique<Value: Hashable>(_ values: [Value]) -> [Value] {
        var seen: Set<Value> = []
        return values.filter { seen.insert($0).inserted }
    }
}
