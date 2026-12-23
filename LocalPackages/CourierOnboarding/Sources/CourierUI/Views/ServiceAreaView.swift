import CourierDomain
import SwiftUI

struct ServiceAreaView: View {
    let viewModel: ChoiceViewModel<ServiceArea>

    var body: some View {
        ChoiceView(
            screen: .serviceArea,
            title: "Choose a service area",
            subtitle: "Pick the environment where you would prefer to receive delivery offers.",
            picture: ScreenPicture(scene: .town, inColumn: .illustration(.serviceArea, .aboveButtons)),
            viewModel: viewModel,
            label: \.title,
            icon: \.icon
        )
    }
}
