import Foundation
import SwiftUI

/// Every interface icon the design supplies, drawn on a 24-point grid and tinted by the view that shows it.
///
/// The raw value is the asset name in `DesignSystem.xcassets/Icons`.
public enum Icon: String, CaseIterable, Sendable {
    case back
    case bag
    case bicycle
    case car
    case check
    case city
    case clock
    case document
    case helmet
    case house
    case map
    case mix
    case phone
    case privacy
    case scooter
    case sliders
    case vest

    /// Name and bundle for UIKit, which cannot use `image`.
    public var assetName: String { "Icons/\(rawValue)" }

    public static let bundle = Bundle.module

    public var image: Image {
        Image(assetName, bundle: Self.bundle)
    }
}
