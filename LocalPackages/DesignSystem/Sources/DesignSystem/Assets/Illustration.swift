import SwiftUI

/// Every illustration the design supplies, with light and dark artwork where they differ.
///
/// Illustrations are decoration: `IllustrationView` hides them from VoiceOver, and a screen drops them when space is short.
public enum Illustration: String, CaseIterable, Sendable {
    case welcome
    case serviceArea = "service-area"
    case availability
    case parcel
    case ready

    /// Parts that `SceneView` puts together into a picture of any size.
    case sceneParcel = "scene-parcel"
    case sceneParcelMoving = "scene-parcel-moving"
    case sceneCar = "scene-car"
    case sceneReady = "scene-ready"
    case sceneSkyline = "scene-skyline"
    case sceneSky = "scene-sky"

    /// Size on the 390-point reference frame.
    public var size: CGSize {
        switch self {
        case .welcome: CGSize(width: 390, height: 300)
        case .serviceArea: CGSize(width: 390, height: 150)
        case .availability: CGSize(width: 200, height: 190)
        case .parcel: CGSize(width: 124, height: 124)
        case .ready: CGSize(width: 390, height: 230)
        case .sceneParcel: CGSize(width: 208, height: 152)
        case .sceneParcelMoving: CGSize(width: 224, height: 152)
        case .sceneCar: CGSize(width: 273, height: 154)
        case .sceneReady: CGSize(width: 390, height: 204)
        case .sceneSkyline: CGSize(width: 390, height: 116)
        case .sceneSky: CGSize(width: 180, height: 80)
        }
    }

    /// Whether the artwork spans the screen from edge to edge and so scales with its width.
    public var isFullWidth: Bool {
        switch self {
        case .welcome, .serviceArea, .ready: true
        case .availability, .parcel, .sceneParcel, .sceneParcelMoving, .sceneCar, .sceneReady, .sceneSkyline, .sceneSky: false
        }
    }

    /// The height the artwork takes on a screen of the given width.
    public func height(forWidth width: CGFloat) -> CGFloat {
        isFullWidth ? size.height * width / size.width : size.height
    }

    /// The empty strip at the top of the artwork, which content above it may use.
    public func emptyTop(forWidth width: CGFloat) -> CGFloat {
        self == .serviceArea ? 40 * width / size.width : 0
    }

    var assetName: String { "Illustrations/\(rawValue)" }
}

public struct IllustrationView: View {
    private let illustration: Illustration

    public init(_ illustration: Illustration) {
        self.illustration = illustration
    }

    public var body: some View {
        Image(illustration.assetName, bundle: .module)
            .resizable()
            .aspectRatio(illustration.size, contentMode: .fit)
            .frame(maxWidth: illustration.isFullWidth ? .infinity : illustration.size.width)
            .accessibilityHidden(true)
    }
}
