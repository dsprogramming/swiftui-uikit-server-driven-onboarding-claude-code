import CourierDomain
import SwiftUI

struct ServiceAreaView: View {
    let viewModel: ChoiceViewModel<ServiceArea>

    var body: some View {
        ChoiceView(
            screen: .serviceArea,
            title: "Choose a service area",
            subtitle: "Pick the environment where you would prefer to receive delivery offers.",
            viewModel: viewModel,
            label: \.title
        )
    }
}
