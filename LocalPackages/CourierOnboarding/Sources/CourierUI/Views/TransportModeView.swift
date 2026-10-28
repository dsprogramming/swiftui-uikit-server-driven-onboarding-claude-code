import CourierDomain
import SwiftUI

struct TransportModeView: View {
    let viewModel: ChoiceViewModel<TransportMode>

    var body: some View {
        ChoiceView(
            screen: .transportMode,
            title: "Choose your transport",
            subtitle: "Select the option you expect to use for most deliveries.",
            viewModel: viewModel,
            label: \.title
        )
    }
}
