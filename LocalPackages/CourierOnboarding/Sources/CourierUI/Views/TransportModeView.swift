import CourierDomain
import DesignSystem
import SwiftUI

struct TransportModeView: View {
    let viewModel: ChoiceViewModel<TransportMode>

    var body: some View {
        ChoiceView(
            screen: .transportMode,
            title: "Choose your transport",
            subtitle: "Select the option you expect to use for most deliveries.",
            picture: ScreenPicture(scene: viewModel.selected?.scene ?? .parcel(with: []), inColumn: .sceneBehindTitle),
            viewModel: viewModel,
            label: \.title,
            icon: \.icon
        )
    }
}
