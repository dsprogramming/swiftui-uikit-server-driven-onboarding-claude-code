import Foundation

/// Reads the catalog from the source tree, because a host test run does not compile asset catalogs.
enum AssetCatalog {
    struct RGB: Equatable, Sendable {
        let red: Double
        let green: Double
        let blue: Double

        init(red: Double, green: Double, blue: Double) {
            self.red = red
            self.green = green
            self.blue = blue
        }

        init(hex: UInt32) {
            red = Double((hex >> 16) & 0xFF)
            green = Double((hex >> 8) & 0xFF)
            blue = Double(hex & 0xFF)
        }

        /// WCAG 2 contrast ratio.
        func contrast(with other: RGB) -> Double {
            let lighter = max(luminance, other.luminance)
            let darker = min(luminance, other.luminance)
            return (lighter + 0.05) / (darker + 0.05)
        }

        private var luminance: Double {
            func linear(_ value: Double) -> Double {
                let share = value / 255
                return share <= 0.04045 ? share / 12.92 : pow((share + 0.055) / 1.055, 2.4)
            }
            return 0.2126 * linear(red) + 0.7152 * linear(green) + 0.0722 * linear(blue)
        }
    }

    struct Colors: Equatable, Sendable {
        let light: RGB
        let dark: RGB
    }

    struct MalformedColor: Error {}

    private static let root = URL(filePath: #filePath)
        .deletingLastPathComponent()
        .appending(path: "../../Sources/DesignSystem/Resources/DesignSystem.xcassets")
        .standardizedFileURL

    /// Names of the sets with the given extension in one folder of the catalog.
    static func names(in folder: String, type: String) throws -> Set<String> {
        let entries = try FileManager.default.contentsOfDirectory(
            at: root.appending(path: folder),
            includingPropertiesForKeys: nil
        )
        return Set(entries.filter { $0.pathExtension == type }.map { $0.deletingPathExtension().lastPathComponent })
    }

    static func colors(named name: String) throws -> Colors {
        let data = try Data(contentsOf: root.appending(path: "Colors/\(name).colorset/Contents.json"))
        let contents = try JSONDecoder().decode(ColorSet.self, from: data)
        guard let light = contents.colors.first(where: { $0.appearances == nil }),
              let dark = contents.colors.first(where: { $0.appearances?.first?.value == "dark" }) else {
            throw MalformedColor()
        }
        return try Colors(light: light.color.rgb(), dark: dark.color.rgb())
    }
}

/// The part of a colour set's `Contents.json` the tests need.
private struct ColorSet: Decodable {
    let colors: [ColorSetEntry]
}

private struct ColorSetEntry: Decodable {
    let color: ColorSetValue
    let appearances: [ColorSetAppearance]?
}

private struct ColorSetAppearance: Decodable {
    let value: String
}

private struct ColorSetValue: Decodable {
    let components: [String: String]

    func rgb() throws -> AssetCatalog.RGB {
        try AssetCatalog.RGB(red: component("red"), green: component("green"), blue: component("blue"))
    }

    private func component(_ name: String) throws -> Double {
        guard let text = components[name], let value = UInt8(text.dropFirst(2), radix: 16) else {
            throw AssetCatalog.MalformedColor()
        }
        return Double(value)
    }
}
