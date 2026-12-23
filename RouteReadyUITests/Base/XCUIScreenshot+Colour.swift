import CoreGraphics
import XCTest

extension XCUIScreenshot {
    /// The part of the screen, from 0 to 1, drawn in the coral of the parcel, which is the same in both appearances.
    ///
    /// Pictures are hidden from accessibility, so no element query can tell whether one is there.
    var shareOfParcelColour: Double {
        guard let source = image.cgImage else { return 0 }
        let side = 200
        var pixels = [UInt8](repeating: 0, count: side * side * 4)
        let drawn = pixels.withUnsafeMutableBytes { buffer in
            guard let context = CGContext(
                data: buffer.baseAddress,
                width: side,
                height: side,
                bitsPerComponent: 8,
                bytesPerRow: side * 4,
                space: CGColorSpaceCreateDeviceRGB(),
                bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
            ) else { return false }
            context.draw(source, in: CGRect(x: 0, y: 0, width: side, height: side))
            return true
        }
        guard drawn else { return 0 }
        let matching = stride(from: 0, to: pixels.count, by: 4).filter { index in
            pixels[index] > 235 && (110...165).contains(pixels[index + 1]) && (70...130).contains(pixels[index + 2])
        }
        return Double(matching.count) / Double(side * side)
    }
}
