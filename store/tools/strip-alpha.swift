import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

// Redraw a PNG into an opaque bitmap (no alpha channel), composited on white.
// Apple rejects App Store screenshots and icons that carry alpha/transparency.
for path in CommandLine.arguments.dropFirst() {
    let url = URL(fileURLWithPath: path)
    guard let src = CGImageSourceCreateWithURL(url as CFURL, nil),
          let img = CGImageSourceCreateImageAtIndex(src, 0, nil) else {
        print("SKIP (unreadable): \(path)"); continue
    }
    let w = img.width, h = img.height
    guard let ctx = CGContext(data: nil, width: w, height: h,
                              bitsPerComponent: 8, bytesPerRow: 0,
                              space: CGColorSpaceCreateDeviceRGB(),
                              bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue) else {
        print("SKIP (no context): \(path)"); continue
    }
    ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: 1))
    ctx.fill(CGRect(x: 0, y: 0, width: w, height: h))
    ctx.draw(img, in: CGRect(x: 0, y: 0, width: w, height: h))
    guard let out = ctx.makeImage(),
          let dest = CGImageDestinationCreateWithURL(url as CFURL, UTType.png.identifier as CFString, 1, nil) else {
        print("SKIP (no output): \(path)"); continue
    }
    CGImageDestinationAddImage(dest, out, nil)
    print(CGImageDestinationFinalize(dest) ? "OK   \(url.lastPathComponent)" : "FAIL \(url.lastPathComponent)")
}
