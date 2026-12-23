import SwiftUI

/// What stands on the road in a scene.
public enum SceneSubject: Equatable, Sendable {
    /// The parcel, with an icon in a bubble for each thing it brings along.
    case parcel(with: [Icon])
    case movingParcel
    case car
    case clock
    case ready

    /// The town alone.
    case town

    var illustration: Illustration? {
        switch self {
        case .parcel: .sceneParcel
        case .movingParcel: .sceneParcelMoving
        case .car: .sceneCar
        case .clock: .availability
        case .ready: .sceneReady
        case .town: nil
        }
    }

    var bubbles: [Icon] {
        if case let .parcel(icons) = self { icons } else { [] }
    }
}

/// A picture that fills any area: sky, town, and road stretch to its size, and the subject stays whole in the middle.
///
/// It is decoration, so VoiceOver skips it.
public struct SceneView: View {
    private let subject: SceneSubject
    private let showsSun: Bool
    private let insets: EdgeInsets
    private let isBehindTitle: Bool

    /// - Parameters:
    ///   - showsSun: Off where a title is drawn over the sky.
    ///   - insets: What the bars and the camera cover, which the sun stays clear of.
    public init(_ subject: SceneSubject, showsSun: Bool, insets: EdgeInsets = EdgeInsets()) {
        self.subject = subject
        self.showsSun = showsSun
        self.insets = insets
        isBehindTitle = false
    }

    /// A low scene to put behind the title of a one-column screen, with the subject at the trailing edge, beside the words.
    public init(behindTitle subject: SceneSubject) {
        self.subject = subject
        showsSun = false
        insets = EdgeInsets()
        isBehindTitle = true
    }

    public var body: some View {
        GeometryReader { proxy in
            // Never zero, because a dashed line cannot have dashes without length.
            let fitting = max(0.01, min(proxy.size.width / Self.frame.width, proxy.size.height / Self.frame.height))
            let scale = isBehindTitle ? SceneMetrics.behindTitleScale : fitting
            let road = isBehindTitle ? SceneMetrics.behindTitleRoad : Self.roadHeight * scale
            ZStack(alignment: .bottom) {
                ColorToken.sceneSky.color
                if showsSun {
                    image(.sceneSky, scale: scale)
                        .padding(.trailing, max(Self.sunInset * scale, insets.trailing))
                        .padding(.top, max(Self.sunInset * scale, insets.top))
                        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .topTrailing)
                }
                town(width: proxy.size.width, scale: subject.illustration == nil ? scale * Self.townAloneScale : scale)
                    .opacity(isBehindTitle ? Self.townOpacityBehindTitle : 1)
                    .padding(.bottom, road)
                if let illustration = subject.illustration {
                    image(illustration, scale: scale)
                        .background(alignment: .top) { bubbles(scale: scale) }
                        .padding(.bottom, road)
                        .frame(width: isBehindTitle ? SceneMetrics.behindTitleSubject : nil)
                        .padding(.trailing, isBehindTitle ? SceneMetrics.behindTitleTrailing : 0)
                        .frame(maxWidth: .infinity, alignment: isBehindTitle ? .trailing : .center)
                }
                RoadView(scale: isBehindTitle ? scale / 2 : scale)
                    .frame(height: road)
            }
            .frame(width: proxy.size.width, height: proxy.size.height)
            .clipped()
        }
        .accessibilityHidden(true)
    }

    private func image(_ illustration: Illustration, scale: CGFloat) -> some View {
        Image(illustration.assetName, bundle: .module)
            .resizable()
            .frame(width: illustration.size.width * scale, height: illustration.size.height * scale)
    }

    /// One strip repeated from the middle outwards. The count stays odd, so a strip is always centred behind the subject.
    private func town(width: CGFloat, scale: CGFloat) -> some View {
        let strip = Illustration.sceneSkyline.size.width * scale
        let onEachSide = strip > 0 ? Int((width / strip / 2 + 0.5).rounded(.down)) : 0
        return HStack(spacing: 0) {
            ForEach(-onEachSide...onEachSide, id: \.self) { _ in
                image(.sceneSkyline, scale: scale)
            }
        }
        .fixedSize()
        .frame(width: width)
    }

    /// Bubbles stand on an arc over the parcel, spread evenly whatever their number.
    private func bubbles(scale: CGFloat) -> some View {
        let icons = subject.bubbles
        return ZStack {
            ForEach(Array(icons.enumerated()), id: \.offset) { index, icon in
                let angle = Self.bubbleAngle(index: index, count: icons.count)
                icon.image
                    .resizable()
                    .frame(width: Self.bubbleIcon * scale, height: Self.bubbleIcon * scale)
                    .foregroundStyle(ColorToken.icon)
                    .frame(width: Self.bubble * scale, height: Self.bubble * scale)
                    .background(ColorToken.sceneBubble, in: Circle())
                    .offset(x: -cos(angle) * Self.bubbleArc.width * scale, y: -sin(angle) * Self.bubbleArc.height * scale)
            }
        }
        .frame(height: 0)
    }

    nonisolated static func bubbleAngle(index: Int, count: Int) -> CGFloat {
        guard count > 1 else { return .pi / 2 }
        let edge = CGFloat.pi / 18
        return edge + CGFloat(index) * (.pi - 2 * edge) / CGFloat(count - 1)
    }

    /// The area the scene is drawn for; a larger one enlarges the subject.
    private static let frame = CGSize(width: 390, height: 314)
    private static let roadHeight: CGFloat = 64
    private static let sunInset: CGFloat = 36
    private static let townAloneScale: CGFloat = 1.35

    /// Faint, so the words over the town stay easy to read.
    private static let townOpacityBehindTitle = 0.45
    private static let bubble: CGFloat = 64
    private static let bubbleIcon: CGFloat = 36
    private static let bubbleArc = CGSize(width: 118, height: 62)
}

private struct RoadView: View {
    let scale: CGFloat

    private static let marking: CGFloat = 4

    /// Length of a dash and of the gap after it.
    private static let dash: CGFloat = 36

    var body: some View {
        ColorToken.sceneRoad.color
            .overlay {
                DashedLine()
                    .stroke(
                        ColorToken.sceneRoadMarking,
                        style: StrokeStyle(lineWidth: Self.marking * scale, lineCap: .round, dash: [Self.dash * scale, Self.dash * scale])
                    )
                    .frame(height: Self.marking * scale)
            }
            .clipped()
    }
}

private struct DashedLine: Shape {
    func path(in rect: CGRect) -> Path {
        Path { path in
            path.move(to: CGPoint(x: rect.minX, y: rect.midY))
            path.addLine(to: CGPoint(x: rect.maxX, y: rect.midY))
        }
    }
}
