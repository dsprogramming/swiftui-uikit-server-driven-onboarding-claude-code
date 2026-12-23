import CourierDomain
import SwiftUI

struct ServiceAreaView: View {
    let viewModel: ChoiceViewModel<ServiceArea>

    var body: some View {
        ChoiceView(
            screen: .serviceArea,
            title: "Choose a service area",
            subtitle: "Pick the environment where you would prefer to receive delivery offers.",
            scene: .town,
            artwork: ScreenArtwork(illustration: .serviceArea, placement: .aboveButtons),
            viewModel: viewModel,
            label: \.title,
            icon: \.icon
        )
    }
}
