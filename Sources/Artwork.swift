import AppKit
import ImageIO
import UniformTypeIdentifiers

/// The app icon, the menu bar icon and the README sprites, all drawn from the same pixel art.
enum Artwork {
    /// Classic as line art: only its dark pixels, so it works as a template image in the menu bar.
    static func statusIcon() -> NSImage {
        let px = BuddyKind.classic.pixels(.idle)
        var mask = Pixels(repeating: 0, count: 256)
        for (i, v) in px.enumerated() where v >> 24 > 0 {
            let r = Double((v >> 16) & 0xFF), g = Double((v >> 8) & 0xFF), b = Double(v & 0xFF)
            if (0.299 * r + 0.587 * g + 0.114 * b) / 255 < 0.45 { mask[i] = 0xFF00_0000 }
        }
        let source = SpriteCache.makeImage(mask, width: 16, height: 16)
        let rep = bitmap(36, 36) { ctx in
            ctx.interpolationQuality = .none
            ctx.draw(source, in: CGRect(x: 2, y: 2, width: 32, height: 32))
        }
        let image = NSImage(size: NSSize(width: 18, height: 18))
        image.addRepresentation(rep)
        image.isTemplate = true
        return image
    }

    static func writeAppIcon(to url: URL) {
        let rep = bitmap(1024, 1024) { ctx in
            let space = CGColorSpace(name: CGColorSpace.sRGB)!
            func color(_ hex: UInt32, _ a: CGFloat = 1) -> CGColor {
                CGColor(srgbRed: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
                        blue: CGFloat(hex & 0xFF) / 255, alpha: a)
            }
            let box = CGRect(x: 100, y: 100, width: 824, height: 824)
            let squircle = CGPath(roundedRect: box, cornerWidth: 186, cornerHeight: 186, transform: nil)

            ctx.saveGState()
            ctx.setShadow(offset: CGSize(width: 0, height: -12), blur: 28, color: color(0x000000, 0.3))
            ctx.addPath(squircle); ctx.setFillColor(color(0x5E5CE6)); ctx.fillPath()
            ctx.restoreGState()

            ctx.saveGState()
            ctx.addPath(squircle); ctx.clip()
            let sky = CGGradient(colorsSpace: space, colors: [color(0x7DD3FC), color(0x6C7BF2), color(0x8B5CF6)] as CFArray,
                                 locations: [0, 0.55, 1])!
            ctx.drawLinearGradient(sky, start: CGPoint(x: 100, y: 924), end: CGPoint(x: 924, y: 100), options: [])
            // A faint pixel grid, like a sprite editor.
            ctx.setFillColor(color(0xFFFFFF, 0.06))
            for x in stride(from: 100, to: 924, by: 41) {
                for y in stride(from: 100, to: 924, by: 41) where (x / 41 + y / 41) % 2 == 0 {
                    ctx.fill(CGRect(x: x, y: y, width: 41, height: 41))
                }
            }
            // Ground shadow
            ctx.setFillColor(color(0x1E1B4B, 0.28))
            ctx.fillEllipse(in: CGRect(x: 262, y: 168, width: 500, height: 64))
            // Classic, big and crisp
            ctx.interpolationQuality = .none
            ctx.draw(SpriteCache.image(.classic, .idle, facingRight: true), in: CGRect(x: 192, y: 192, width: 640, height: 640))
            // A little heart
            ctx.draw(SpriteCache.heart, in: CGRect(x: 712, y: 712, width: 126, height: 108))
            ctx.restoreGState()

            ctx.addPath(squircle); ctx.setStrokeColor(color(0xFFFFFF, 0.14)); ctx.setLineWidth(2); ctx.strokePath()
        }
        try? rep.representation(using: .png, properties: [:])?.write(to: url)
        print("✓ \(url.path)")
    }

    /// One PNG and one walking GIF per buddy, plus a GIF of the whole cast in a line.
    static func writeSprites(to folder: URL) {
        try? FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        for kind in BuddyKind.all {
            let png = folder.appendingPathComponent("buddy-\(kind.id).png")
            try? SpriteCache.nsImage(kind, .idle, scale: 10).tiffRepresentation
                .flatMap(NSBitmapImageRep.init(data:))?
                .representation(using: .png, properties: [:])?
                .write(to: png)
            let frames = (0..<12).map { tick -> CGImage in
                let pose: Pose = .walk(tick % kind.walkFrames)
                let hop = !kind.rolls && tick % 2 == 1 ? 1 : 0
                return frame(width: 16, height: 18, scale: 6) { ctx, unit in
                    ctx.draw(SpriteCache.image(kind, pose, facingRight: true),
                             in: CGRect(x: 0, y: CGFloat(hop) * unit, width: 16 * unit, height: 16 * unit))
                }
            }
            writeGIF(frames, delay: 0.13, to: folder.appendingPathComponent("buddy-\(kind.id).gif"))
        }

        // The parade: everyone walking in a line.
        let cast = BuddyKind.all
        let parade = (0..<12).map { tick -> CGImage in
            frame(width: 18 * cast.count, height: 18, scale: 5) { ctx, unit in
                for (i, kind) in cast.enumerated() {
                    let hop = !kind.rolls && (tick + i) % 2 == 1 ? 1 : 0
                    ctx.draw(SpriteCache.image(kind, .walk((tick + i) % kind.walkFrames), facingRight: true),
                             in: CGRect(x: CGFloat(i * 18 + 1) * unit, y: CGFloat(hop) * unit, width: 16 * unit, height: 16 * unit))
                }
            }
        }
        writeGIF(parade, delay: 0.13, to: folder.appendingPathComponent("parade.gif"))
        print("✓ \(folder.path)")
    }

    // MARK: Helpers

    private static func bitmap(_ w: Int, _ h: Int, _ draw: (CGContext) -> Void) -> NSBitmapImageRep {
        let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: w, pixelsHigh: h, bitsPerSample: 8,
                                   samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                                   colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
        NSGraphicsContext.saveGraphicsState()
        NSGraphicsContext.current = NSGraphicsContext(bitmapImageRep: rep)
        draw(NSGraphicsContext.current!.cgContext)
        NSGraphicsContext.restoreGraphicsState()
        return rep
    }

    private static func frame(width: Int, height: Int, scale: Int, _ draw: (CGContext, CGFloat) -> Void) -> CGImage {
        let rep = bitmap(width * scale, height * scale) { ctx in
            ctx.interpolationQuality = .none
            draw(ctx, CGFloat(scale))
        }
        return rep.cgImage!
    }

    private static func writeGIF(_ frames: [CGImage], delay: Double, to url: URL) {
        guard let dest = CGImageDestinationCreateWithURL(url as CFURL, UTType.gif.identifier as CFString, frames.count, nil) else { return }
        CGImageDestinationSetProperties(dest, [kCGImagePropertyGIFDictionary: [kCGImagePropertyGIFLoopCount: 0]] as CFDictionary)
        for f in frames {
            CGImageDestinationAddImage(dest, f, [kCGImagePropertyGIFDictionary: [kCGImagePropertyGIFDelayTime: delay]] as CFDictionary)
        }
        CGImageDestinationFinalize(dest)
    }
}
