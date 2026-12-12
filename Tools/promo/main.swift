// Draws the README images: banner, hero (light + dark) and the social preview.
//
//   ./build.sh
//   swiftc -O -o build/promo Tools/promo/main.swift Sources/Sprites.swift
//   build/promo docs/images build/icon-1024.png
//
// The hero uses docs/images/settings-light.png and settings-dark.png, screenshots of the real window.
import AppKit

let args = CommandLine.arguments
guard args.count >= 3 else { print("usage: promo <out-dir> <icon-1024.png>"); exit(1) }
let outDir = URL(fileURLWithPath: args[1])
let icon = NSImage(contentsOfFile: args[2])!

func rgb(_ hex: UInt32, _ a: CGFloat = 1) -> NSColor {
    NSColor(srgbRed: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255,
            blue: CGFloat(hex & 0xFF) / 255, alpha: a)
}

func render(_ w: Int, _ h: Int, _ draw: (CGContext, CGFloat, CGFloat) -> Void) -> NSBitmapImageRep {
    let rep = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: w, pixelsHigh: h, bitsPerSample: 8,
                               samplesPerPixel: 4, hasAlpha: true, isPlanar: false,
                               colorSpaceName: .deviceRGB, bytesPerRow: 0, bitsPerPixel: 0)!
    NSGraphicsContext.saveGraphicsState()
    let g = NSGraphicsContext(bitmapImageRep: rep)!
    NSGraphicsContext.current = g
    draw(g.cgContext, CGFloat(w), CGFloat(h))
    NSGraphicsContext.restoreGraphicsState()
    return rep
}

func save(_ rep: NSBitmapImageRep, _ name: String) {
    let url = outDir.appendingPathComponent(name)
    try! rep.representation(using: .png, properties: [:])!.write(to: url)
    print("✓ \(url.path)")
}

func text(_ s: String, _ size: CGFloat, _ weight: NSFont.Weight, _ color: NSColor, kern: CGFloat = 0) -> NSAttributedString {
    NSAttributedString(string: s, attributes: [.font: NSFont.systemFont(ofSize: size, weight: weight),
                                               .foregroundColor: color, .kern: kern])
}

func drawCentered(_ a: NSAttributedString, cx: CGFloat, top: CGFloat, height H: CGFloat) {
    let s = a.size()
    a.draw(at: CGPoint(x: cx - s.width / 2, y: H - top - s.height))
}

func gradient(_ colors: [NSColor]) -> CGGradient {
    let locs = colors.indices.map { CGFloat($0) / CGFloat(max(colors.count - 1, 1)) }
    return CGGradient(colorsSpace: CGColorSpace(name: CGColorSpace.sRGB)!, colors: colors.map(\.cgColor) as CFArray, locations: locs)!
}

/// Draws a sprite with hard pixel edges. `bottomLeft` is in points, `unit` is points per pixel.
func sprite(_ ctx: CGContext, _ image: CGImage, at bottomLeft: CGPoint, unit: CGFloat, shadow: Bool = true) {
    ctx.saveGState()
    ctx.interpolationQuality = .none
    if shadow { ctx.setShadow(offset: CGSize(width: 0, height: -unit * 0.6), blur: unit * 1.2, color: rgb(0x000000, 0.25).cgColor) }
    ctx.draw(image, in: CGRect(x: bottomLeft.x, y: bottomLeft.y, width: CGFloat(image.width) * unit, height: CGFloat(image.height) * unit))
    ctx.restoreGState()
}

/// The classic arrow pointer as pixel art.
let pointer = { () -> CGImage in
    let rows = [
        "K...........", "KK..........", "KWK.........", "KWWK........", "KWWWK.......", "KWWWWK......",
        "KWWWWWK.....", "KWWWWWWK....", "KWWWWWWWK...", "KWWWWWWWWK..", "KWWWWWWWWWK.", "KWWWWWWKKKKK",
        "KWWWKWWK....", "KWWKKWWK....", "KWK..KWWK...", "KK...KWWK...", "K.....KWWK..", "......KWWK..", ".......KK...",
    ]
    var px = Pixels(repeating: 0, count: 12 * rows.count)
    for (y, row) in rows.enumerated() {
        for (x, ch) in row.enumerated() {
            if ch == "K" { px[y * 12 + x] = 0xFF1C_1C1E }
            if ch == "W" { px[y * 12 + x] = 0xFFFF_FFFF }
        }
    }
    return SpriteCache.makeImage(px, width: 12, height: rows.count)
}()

// MARK: - Hero

struct Theme {
    let name: String
    let bg: [NSColor], grid: NSColor, title: NSColor, subtitle: NSColor, ground: NSColor
}
let themes = [
    Theme(name: "light", bg: [rgb(0xF4F1FF), rgb(0xFCEFF7)], grid: rgb(0x6C5CE7, 0.05),
          title: rgb(0x1D1D1F), subtitle: rgb(0x6E6E73), ground: rgb(0x6C5CE7, 0.10)),
    Theme(name: "dark", bg: [rgb(0x13102A), rgb(0x0A0814)], grid: rgb(0xFFFFFF, 0.035),
          title: rgb(0xF5F5F7), subtitle: rgb(0xA1A1A6), ground: rgb(0x000000, 0.35)),
]

for t in themes {
    let settings = NSImage(contentsOfFile: outDir.appendingPathComponent("settings-\(t.name).png").path)!
    let rep = render(1840, 1150) { ctx, W, H in
        ctx.drawLinearGradient(gradient(t.bg), start: CGPoint(x: 0, y: H), end: CGPoint(x: W, y: 0), options: [])
        ctx.setFillColor(t.grid.cgColor)
        for x in stride(from: 0, to: Int(W), by: 46) {
            for y in stride(from: 0, to: Int(H), by: 46) where (x / 46 + y / 46) % 2 == 0 {
                ctx.fill(CGRect(x: x, y: y, width: 46, height: 46))
            }
        }

        drawCentered(text("Tiny friends for your Mac.", 88, .bold, t.title, kern: -1.5), cx: W / 2, top: 84, height: H)
        drawCentered(text("Pixel buddies that follow your pointer around the desktop. Free and open source.", 32, .regular, t.subtitle),
                     cx: W / 2, top: 196, height: H)

        // The settings window on the right
        // The screenshot is 2× and carries 144 dpi, so its size is in points.
        let sh = min(H - 300, settings.size.height * 0.9), sw = settings.size.width * sh / settings.size.height
        settings.draw(in: CGRect(x: W - sw - 56, y: H - 286 - sh, width: sw, height: sh))

        // A conga line walking up to the pointer
        let unit: CGFloat = 8
        let pointerAt = CGPoint(x: 960, y: 640)
        sprite(ctx, pointer, at: pointerAt, unit: 6)
        let line: [(BuddyKind, Pose)] = [(.classic, .walk(0)), (.floppy, .walk(1)), (.spinny, .walk(1)), (.pomme, .walk(1)), (.command, .walk(0))]
        for (i, (kind, pose)) in line.enumerated() {
            let x = pointerAt.x - 190 - CGFloat(i) * 150
            let y = pointerAt.y - 130 - CGFloat(i) * 40 + (i % 2 == 1 && !kind.rolls ? unit : 0)
            ctx.setFillColor(t.ground.cgColor)
            ctx.fillEllipse(in: CGRect(x: x + 14, y: pointerAt.y - 136 - CGFloat(i) * 40, width: 100, height: 14))
            sprite(ctx, SpriteCache.image(kind, pose, facingRight: true), at: CGPoint(x: x, y: y), unit: unit)
        }
        // A pat for the leader
        sprite(ctx, SpriteCache.heart, at: CGPoint(x: pointerAt.x - 190 + 44, y: pointerAt.y - 130 + 150), unit: 6, shadow: false)

        // Notchy napping, Clicky wandering off
        let napAt = CGPoint(x: 96, y: 96)
        ctx.setFillColor(t.ground.cgColor)
        ctx.fillEllipse(in: CGRect(x: napAt.x + 14, y: napAt.y - 6, width: 100, height: 14))
        sprite(ctx, SpriteCache.image(.notchy, .sleep(0), facingRight: true), at: napAt, unit: unit)
        sprite(ctx, SpriteCache.zee, at: CGPoint(x: napAt.x + 104, y: napAt.y + 120), unit: 5, shadow: false)
        sprite(ctx, SpriteCache.zee, at: CGPoint(x: napAt.x + 140, y: napAt.y + 165), unit: 3.5, shadow: false)
        ctx.setFillColor(t.ground.cgColor)
        ctx.fillEllipse(in: CGRect(x: 660 + 14, y: 120 - 6, width: 100, height: 14))
        sprite(ctx, SpriteCache.image(.clicky, .walk(0), facingRight: false), at: CGPoint(x: 660, y: 120), unit: unit)
    }
    save(rep, "hero-\(t.name).png")
}

// MARK: - Banner

for (name, color) in [("banner.png", rgb(0x1D1D1F)), ("banner-dark.png", rgb(0xF5F5F7))] {
    let word = text("MacBuddy", 210, .bold, color, kern: -5)
    let ws = word.size()
    let iconSize: CGFloat = 354
    let rep = render(Int(iconSize + 24 + ws.width + 10), 354) { ctx, W, H in
        icon.draw(in: CGRect(x: -20, y: 0, width: iconSize, height: iconSize))
        word.draw(at: CGPoint(x: iconSize + 4, y: (H - ws.height) / 2 + 6))
    }
    save(rep, name)
}

// MARK: - Social preview

let social = render(1280, 640) { ctx, W, H in
    ctx.drawLinearGradient(gradient([rgb(0x2A1B5E), rgb(0x0E0A1F)]), start: CGPoint(x: 0, y: H), end: CGPoint(x: W, y: 0), options: [])
    ctx.setFillColor(rgb(0xFFFFFF, 0.035).cgColor)
    for x in stride(from: 0, to: Int(W), by: 40) {
        for y in stride(from: 0, to: Int(H), by: 40) where (x / 40 + y / 40) % 2 == 0 { ctx.fill(CGRect(x: x, y: y, width: 40, height: 40)) }
    }
    let word = text("MacBuddy", 120, .bold, rgb(0xF5F5F7), kern: -3)
    let ws = word.size()
    let iconSize: CGFloat = 170
    let x0 = W / 2 - (iconSize - 16 + ws.width) / 2
    icon.draw(in: CGRect(x: x0 - 14, y: 380, width: iconSize, height: iconSize))
    word.draw(at: CGPoint(x: x0 + iconSize - 16, y: 380 + (iconSize - ws.height) / 2 + 4))
    drawCentered(text("Tiny pixel friends for your Mac.", 46, .semibold, rgb(0xEBE6FF)), cx: W / 2, top: 290, height: H)
    // Everyone in a line at the bottom
    let cast = BuddyKind.all
    let unit: CGFloat = 7, gap: CGFloat = 16
    let total = CGFloat(cast.count) * 16 * unit + CGFloat(cast.count - 1) * gap
    for (i, kind) in cast.enumerated() {
        let x = W / 2 - total / 2 + CGFloat(i) * (16 * unit + gap)
        sprite(ctx, SpriteCache.image(kind, i % 2 == 0 ? .idle : .walk(1), facingRight: true), at: CGPoint(x: x, y: 70), unit: unit)
    }
}
save(social, "social-preview.png")
