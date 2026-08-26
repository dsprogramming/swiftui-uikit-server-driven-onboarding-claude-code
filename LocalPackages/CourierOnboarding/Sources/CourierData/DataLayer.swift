import CourierDomain
import Foundation
import os

public enum OnboardingResource: String, CaseIterable, Sendable {
    case flow
    case config
}

public protocol OnboardingResourceLoading: Sendable {
    func load(_ resource: OnboardingResource) async throws -> Data
}

public struct BundledOnboardingResourceLoader: OnboardingResourceLoading {
    private let delay: Duration

    public init(delay: Duration = .zero) {
        self.delay = delay
    }

    public func load(_ resource: OnboardingResource) async throws -> Data {
        if delay > .zero { try await Task.sleep(for: delay) }
        guard let url = Bundle.module.url(forResource: resource.rawValue, withExtension: "json") else {
            throw BundledResourceError.resourceMissing(resource)
        }
        return try Data(contentsOf: url)
    }
}

public enum BundledResourceError: Error, Equatable, Sendable {
    case resourceMissing(OnboardingResource)
}

private struct FlowDTO: Decodable {
    let version: Int
    let steps: [StepDTO]
}

private struct StepDTO: Decodable {
    let id: String
    let type: String
    let options: [String]?
}

private struct ConfigDTO: Decodable {
    let version: Int
    let weeklyHours: BoundsDTO
    let equipmentRequirements: [String: [String]]
    let capacity: CapacityDTO
}

private struct BoundsDTO: Decodable {
    let minimum: Decimal
    let maximum: Decimal
}

private struct CapacityDTO: Decodable {
    let baseStopsPerHour: Decimal
    let transportMultipliers: [String: Decimal]
    let areaMultipliers: [String: Decimal]
}

private enum Contract {
    static let supportedVersion = 1
}

enum DataValidationError: Error, Equatable {
    case unsupportedVersion(Int)
    case invalidHoursBounds
    case invalidEquipmentRequirements
    case invalidCapacity
}

private extension TransportMode {
    init?(serverID: String) {
        switch serverID {
        case "bicycle": self = .bicycle
        case "scooter": self = .scooter
        case "car": self = .car
        default: return nil
        }
    }
}

private extension ServiceArea {
    init?(serverID: String) {
        switch serverID {
        case "city_center": self = .cityCenter
        case "residential": self = .residential
        case "mixed": self = .mixed
        default: return nil
        }
    }
}

private extension EquipmentItem {
    init?(serverID: String) {
        switch serverID {
        case "insulated_delivery_bag": self = .insulatedDeliveryBag
        case "phone_mount": self = .phoneMount
        case "protective_helmet": self = .protectiveHelmet
        case "reflective_gear": self = .reflectiveGear
        case "vehicle_documents": self = .vehicleDocuments
        default: return nil
        }
    }
}

private struct FlowMapper {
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

private struct ConfigMapper {
    func map(_ dto: ConfigDTO) throws -> OnboardingConfig {
        guard dto.version == Contract.supportedVersion else {
            throw DataValidationError.unsupportedVersion(dto.version)
        }
        guard let bounds = WeeklyHoursBounds(
            minimum: dto.weeklyHours.minimum,
            maximum: dto.weeklyHours.maximum
        ) else { throw DataValidationError.invalidHoursBounds }

        let equipmentRequirements = Dictionary(
            uniqueKeysWithValues: dto.equipmentRequirements.compactMap { key, values in
                TransportMode(serverID: key).map { transportMode in
                    (transportMode, values.compactMap(EquipmentItem.init(serverID:)))
                }
            }
        )
        guard let equipment = EquipmentConfiguration(requirements: equipmentRequirements) else {
            throw DataValidationError.invalidEquipmentRequirements
        }

        let transport = Dictionary(uniqueKeysWithValues: dto.capacity.transportMultipliers.compactMap { key, value in
            TransportMode(serverID: key).map { ($0, value) }
        })
        let areas = Dictionary(uniqueKeysWithValues: dto.capacity.areaMultipliers.compactMap { key, value in
            ServiceArea(serverID: key).map { ($0, value) }
        })
        guard let capacity = CapacityConfiguration(
            baseStopsPerHour: dto.capacity.baseStopsPerHour,
            transportMultipliers: transport,
            areaMultipliers: areas
        ) else { throw DataValidationError.invalidCapacity }
        return OnboardingConfig(weeklyHoursBounds: bounds, equipment: equipment, capacity: capacity)
    }
}

public struct OnboardingDefinitionRepository: OnboardingDefinitionProviding {
    private static let logger = Logger(subsystem: "io.routeready.mobile", category: "configuration")

    private let source: any OnboardingResourceLoading

    public init(source: any OnboardingResourceLoading) {
        self.source = source
    }

    public func definition() async -> OnboardingDefinition {
        do {
            async let flowData = source.load(.flow)
            async let configData = source.load(.config)
            let decoder = JSONDecoder()
            let flowDTO = try decoder.decode(FlowDTO.self, from: await flowData)
            let configDTO = try decoder.decode(ConfigDTO.self, from: await configData)
            let mapped = try FlowMapper().map(flowDTO)
            let flow = try OnboardingFlowValidator().validate(mapped.steps).prependingWarnings(mapped.warnings)
            return OnboardingDefinition(flow: flow, config: try ConfigMapper().map(configDTO))
        } catch {
            if !(error is CancellationError), !Task.isCancelled {
                Self.logger.error("Using the built-in onboarding configuration: \(String(describing: error), privacy: .public)")
            }
            return BuiltInDefinition.value
        }
    }
}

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
