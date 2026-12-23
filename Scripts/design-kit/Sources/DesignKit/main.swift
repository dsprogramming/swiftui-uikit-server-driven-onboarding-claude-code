import AppKit
import SwiftUI

// Draws the design kit from the real tokens and components, once in light and once in dark.
// A window draws it rather than `ImageRenderer`, which leaves text fields out.

let folder = URL(fileURLWithPath: CommandLine.arguments.dropFirst().first ?? ".")
let pixelsPerPoint = 1.5
NSApplication.shared.setActivationPolicy(.accessory)

for (name, appearance, scheme) in [
    ("light", NSAppearance(named: .aqua), ColorScheme.light),
    ("dark", NSAppearance(named: .darkAqua), .dark)
] {
    let view = NSHostingView(rootView: DesignKitSheet(scheme: scheme).environment(\.colorScheme, scheme))
    view.appearance = appearance
    let size = view.fittingSize
    let window = NSWindow(contentRect: NSRect(origin: .zero, size: size), styleMask: [.borderless], backing: .buffered, defer: false)
    window.appearance = appearance
    window.contentView = view
    view.frame.size = size
    view.layoutSubtreeIfNeeded()
    RunLoop.main.run(until: Date().addingTimeInterval(0.5))

    guard let bitmap = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: Int(size.width * pixelsPerPoint),
        pixelsHigh: Int(size.height * pixelsPerPoint),
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0,
        bitsPerPixel: 0
    ) else { fatalError("The \(name) design kit is too large to draw.") }
    bitmap.size = size
    view.cacheDisplay(in: view.bounds, to: bitmap)
    let file = folder.appending(path: "design-kit-\(name).png")
    try bitmap.representation(using: .png, properties: [:])?.write(to: file)
    print("Wrote \(file.path)")
}
