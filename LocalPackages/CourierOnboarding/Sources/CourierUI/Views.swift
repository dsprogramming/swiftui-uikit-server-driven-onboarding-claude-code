import CourierDomain
import DesignSystem
import SwiftUI

struct OnboardingScaffold<Content: View, Footer: View>: View {
    let title: String
    let subtitle: String?
    let content: Content
    let footer: Footer

    init(
        title: String,
        subtitle: String? = nil,
        @ViewBuilder content: () -> Content,
        @ViewBuilder footer: () -> Footer
    ) {
        self.title = title
        self.subtitle = subtitle
        self.content = content()
        self.footer = footer()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: Spacing.section) {
            VStack(alignment: .leading, spacing: Spacing.element) {
                Text(title)
                    .font(.largeTitle.bold())
                if let subtitle {
                    Text(subtitle)
                        .font(.body)
                        .foregroundStyle(.secondary)
                }
            }
            content
            Spacer(minLength: Spacing.section)
            footer
                .frame(maxWidth: .infinity)
        }
        .padding(Spacing.screenEdge)
    }
}

public struct WelcomeView: View {
    private let onContinue: () -> Void

    public init(onContinue: @escaping () -> Void) {
        self.onContinue = onContinue
    }

    public var body: some View {
        OnboardingScaffold(
            title: "Plan your delivery week",
            subtitle: "Choose how and where you want to work. You can adjust the plan before finishing."
        ) {
            VStack(alignment: .leading, spacing: Spacing.element) {
                Label("A setup driven by a versioned configuration", systemImage: "slider.horizontal.3")
                Label("No account or personal details required", systemImage: "person.crop.circle.badge.checkmark")
                Label("A practical weekly capacity estimate", systemImage: "map")
            }
            .font(.headline)
        } footer: {
            PrimaryButton(title: "Build my plan", action: onContinue)
        }
    }
}

public struct ChoiceView<Option: Hashable & Sendable>: View {
    private let title: String
    private let subtitle: String
    private let label: (Option) -> String
    @Bindable private var viewModel: ChoiceViewModel<Option>

    public init(
        title: String,
        subtitle: String,
        viewModel: ChoiceViewModel<Option>,
        label: @escaping (Option) -> String
    ) {
        self.title = title
        self.subtitle = subtitle
        self.viewModel = viewModel
        self.label = label
    }

    public var body: some View {
        OnboardingScaffold(title: title, subtitle: subtitle) {
            VStack(spacing: Spacing.element) {
                ForEach(viewModel.options, id: \.self) { option in
                    Button {
                        viewModel.select(option)
                    } label: {
                        HStack {
                            Text(label(option))
                            Spacer()
                            Image(systemName: viewModel.selected == option ? "checkmark.circle.fill" : "circle")
                        }
                        .font(.headline)
                        .padding()
                        .frame(maxWidth: .infinity)
                        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))
                    }
                    .buttonStyle(.plain)
                }
            }
        } footer: {
            PrimaryButton(
                title: "Continue",
                isEnabled: viewModel.selected != nil,
                action: viewModel.continueTapped
            )
        }
    }
}

public struct WeeklyHoursView: View {
    @Bindable private var viewModel: WeeklyHoursViewModel

    public init(viewModel: WeeklyHoursViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        OnboardingScaffold(
            title: "Set your weekly availability",
            subtitle: "Use the time you expect to be actively accepting and completing deliveries."
        ) {
            FormField(
                title: "Hours per week",
                placeholder: "For example, 20",
                text: Binding(
                    get: { viewModel.input },
                    set: { viewModel.inputChanged($0) }
                ),
                errorText: viewModel.error?.message
            )
        } footer: {
            PrimaryButton(title: "Continue", action: viewModel.continueTapped)
        }
    }
}

public struct EquipmentReadinessView: View {
    @Bindable private var viewModel: EquipmentReadinessViewModel

    public init(viewModel: EquipmentReadinessViewModel) {
        self.viewModel = viewModel
    }

    public var body: some View {
        OnboardingScaffold(
            title: "Check your equipment",
            subtitle: "Confirm the essentials for your \(viewModel.transportMode.title.lowercased()) setup."
        ) {
            VStack(spacing: Spacing.element) {
                ForEach(viewModel.requiredItems, id: \.self) { item in
                    Button {
                        viewModel.toggle(item)
                    } label: {
                        HStack(spacing: Spacing.element) {
                            Image(systemName: item.systemImage)
                                .frame(width: 24)
                            Text(item.title)
                                .frame(maxWidth: .infinity, alignment: .leading)
                            Image(systemName: viewModel.isConfirmed(item) ? "checkmark.circle.fill" : "circle")
                                .foregroundStyle(viewModel.isConfirmed(item) ? Color.accentColor : Color.secondary)
                        }
                        .font(.headline)
                        .padding()
                        .background(.thinMaterial, in: RoundedRectangle(cornerRadius: 14))
                    }
                    .buttonStyle(.plain)
                }
            }
        } footer: {
            PrimaryButton(
                title: "Continue",
                isEnabled: viewModel.isComplete,
                action: viewModel.continueTapped
            )
        }
    }
}

public struct CapacitySummaryView: View {
    private let input: CapacityInput
    private let equipmentReadiness: EquipmentReadiness
    private let estimate: DeliveryCapacity
    private let onFinish: () -> Void

    public init(
        input: CapacityInput,
        equipmentReadiness: EquipmentReadiness,
        estimate: DeliveryCapacity,
        onFinish: @escaping () -> Void
    ) {
        self.input = input
        self.equipmentReadiness = equipmentReadiness
        self.estimate = estimate
        self.onFinish = onFinish
    }

    public var body: some View {
        OnboardingScaffold(
            title: "Your delivery plan",
            subtitle: "A simple operating estimate based on the choices in this setup."
        ) {
            VStack(alignment: .leading, spacing: Spacing.section) {
                VStack(alignment: .leading, spacing: Spacing.tight) {
                    Text("Estimated weekly capacity")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                    Text("\(estimate.estimatedStops) stops")
                        .font(.system(size: 40, weight: .bold, design: .rounded))
                }
                Divider()
                summaryRow("Transport", input.transportMode.title)
                summaryRow("Equipment", "\(equipmentReadiness.confirmedItems.count) items ready")
                summaryRow("Area", input.serviceArea.title)
                summaryRow("Availability", "\(input.weeklyHours.value.plainText) hours / week")
                Text("This planning estimate is not a guarantee. Actual capacity varies with demand, distance, traffic, and pickup times.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
            }
        } footer: {
            PrimaryButton(title: "Finish setup", action: onFinish)
        }
    }

    private func summaryRow(_ label: String, _ value: String) -> some View {
        HStack {
            Text(label).foregroundStyle(.secondary)
            Spacer()
            Text(value).fontWeight(.semibold)
        }
    }
}

public struct OnboardingLoadingView: View {
    public init() {}

    public var body: some View {
        VStack(spacing: Spacing.element) {
            ProgressView()
            Text("Preparing your setup…")
                .foregroundStyle(.secondary)
        }
    }
}

extension TransportMode {
    var title: String {
        switch self {
        case .bicycle: "Bicycle"
        case .scooter: "Scooter"
        case .car: "Car"
        }
    }
}

extension ServiceArea {
    var title: String {
        switch self {
        case .cityCenter: "City center"
        case .residential: "Residential neighborhoods"
        case .mixed: "A mix of both"
        }
    }
}

extension EquipmentItem {
    var title: String {
        switch self {
        case .insulatedDeliveryBag: "Insulated delivery bag"
        case .phoneMount: "Secure phone mount"
        case .protectiveHelmet: "Protective helmet"
        case .reflectiveGear: "Reflective gear"
        case .vehicleDocuments: "Vehicle documents"
        }
    }

    var systemImage: String {
        switch self {
        case .insulatedDeliveryBag: "shippingbox"
        case .phoneMount: "iphone"
        case .protectiveHelmet: "helmet"
        case .reflectiveGear: "figure.walk"
        case .vehicleDocuments: "doc.text"
        }
    }
}
