import AppKit
import QuartzCore

/// A small borderless window that carries one buddy around. Clicks go straight through it.
final class BuddyWindow: NSPanel {
    init() {
        super.init(contentRect: NSRect(x: 0, y: 0, width: 48, height: 80),
                   styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        isOpaque = false
        backgroundColor = .clear
        hasShadow = false
        level = .floating
        collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary, .ignoresCycle]
        ignoresMouseEvents = true
        isReleasedWhenClosed = false
        hidesOnDeactivate = false
        animationBehavior = .none
    }

    override var canBecomeKey: Bool { false }
    override var canBecomeMain: Bool { false }
    override func constrainFrameRect(_ frameRect: NSRect, to screen: NSScreen?) -> NSRect { frameRect }
}

/// One buddy on the desktop: where it is, what it's doing and how it looks right now.
final class Buddy {
    enum State { case idle, walking, sleeping }

    let kind: BuddyKind
    let window = BuddyWindow()
    private let sprite = CALayer()
    private let effect = CALayer()

    /// Bottom centre of the sprite, in screen coordinates.
    var position: CGPoint
    private(set) var state: State = .idle
    private(set) var facingRight = true
    private var scale: CGFloat = 3
    private var clock = 0.0
    private var stillFor = 0.0
    private var nextBlink = Double.random(in: 2...5)
    private var patAge: Double?
    private var lastKey = ""

    // Roaming
    private var wanderTarget: CGPoint?
    private var wanderPause = 0.0
    private var napLeft = 0.0

    init(kind: BuddyKind, at position: CGPoint, scale: CGFloat) {
        self.kind = kind
        self.position = position
        let root = CALayer()
        window.contentView = NSView()
        window.contentView?.layer = root
        window.contentView?.wantsLayer = true
        for layer in [sprite, effect] {
            layer.magnificationFilter = .nearest
            layer.minificationFilter = .nearest
            layer.actions = ["contents": NSNull(), "position": NSNull(), "bounds": NSNull(), "opacity": NSNull(), "transform": NSNull()]
            root.addSublayer(layer)
        }
        // A soft shadow keeps buddies readable on any wallpaper.
        sprite.shadowColor = NSColor.black.cgColor
        sprite.shadowOpacity = 0.28
        sprite.shadowRadius = 2
        sprite.shadowOffset = CGSize(width: 0, height: -1)
        setScale(scale)
    }

    var spriteSize: CGFloat { 16 * scale }

    /// The middle of the buddy, used to measure how far away the pointer is.
    var center: CGPoint { CGPoint(x: position.x, y: position.y + spriteSize / 2) }

    var frameOnScreen: CGRect {
        CGRect(x: position.x - spriteSize / 2, y: position.y, width: spriteSize, height: spriteSize)
    }

    func setScale(_ newScale: CGFloat) {
        // Always lay out the first time, even when the size matches the default.
        guard newScale != scale || sprite.bounds.width == 0 else { return }
        scale = newScale
        let s = spriteSize
        window.setContentSize(NSSize(width: s, height: s * 1.8))
        CATransaction.begin(); CATransaction.setDisableActions(true)
        sprite.frame = CGRect(x: 0, y: 0, width: s, height: s)
        sprite.shadowRadius = max(1, scale * 0.7)
        CATransaction.commit()
        lastKey = ""
    }

    func show() { window.orderFrontRegardless() }
    func hide() { window.orderOut(nil) }

    func pat() {
        patAge = 0
        state = .idle
        stillFor = 0
        napLeft = 0
    }

    // MARK: Moving

    /// Walks towards `target` until it is `stop` points away.
    func follow(_ target: CGPoint, from point: CGPoint, stop: CGFloat, speed: CGFloat, dt: Double, napsAllowed: Bool, pointerStill: Double) {
        let dx = target.x - point.x, dy = target.y - point.y
        let distance = (dx * dx + dy * dy).squareRoot()

        if state == .sleeping {
            // Sleepers only wake up when the pointer has really moved away.
            if distance > stop * 2.2 || pointerStill < 0.2 && distance > stop * 1.4 {
                state = .idle
            } else {
                advance(dt, moved: false)
                return
            }
        }

        var moved = false
        if distance > stop + 1 {
            let run: CGFloat = distance > 420 ? 1.8 : 1
            let step = min(speed * run * CGFloat(dt), distance - stop)
            position.x += dx / distance * step
            position.y += dy / distance * step
            if abs(dx) > 2 { facingRight = dx > 0 }
            moved = step > 0.3
        }
        state = moved ? .walking : .idle
        if !moved, napsAllowed, stillFor > 5, pointerStill > 5 { state = .sleeping }
        advance(dt, moved: moved)
    }

    /// Wanders around the screen on its own, with the odd nap.
    func roam(in area: CGRect, speed: CGFloat, dt: Double, napsAllowed: Bool) {
        if napLeft > 0 {
            napLeft -= dt
            state = .sleeping
            advance(dt, moved: false)
            if napLeft <= 0 { state = .idle }
            return
        }
        if wanderPause > 0 {
            wanderPause -= dt
            state = .idle
            advance(dt, moved: false)
            return
        }
        if wanderTarget == nil {
            let inset = area.insetBy(dx: spriteSize, dy: spriteSize)
            guard inset.width > 0, inset.height > 0 else { return }
            var t: CGPoint
            repeat {
                t = CGPoint(x: .random(in: inset.minX...inset.maxX), y: .random(in: inset.minY...inset.maxY))
            } while hypot(t.x - position.x, t.y - position.y) < 140
            wanderTarget = t
        }
        guard let t = wanderTarget else { return }
        let dx = t.x - position.x, dy = t.y - position.y
        let distance = (dx * dx + dy * dy).squareRoot()
        if distance < 3 {
            wanderTarget = nil
            wanderPause = .random(in: 1.5...5)
            if napsAllowed, Double.random(in: 0...1) < 0.22 { napLeft = .random(in: 8...16) }
            state = .idle
            advance(dt, moved: false)
            return
        }
        let step = min(speed * 0.75 * CGFloat(dt), distance)
        position.x += dx / distance * step
        position.y += dy / distance * step
        if abs(dx) > 2 { facingRight = dx > 0 }
        state = .walking
        advance(dt, moved: true)
    }

    private func advance(_ dt: Double, moved: Bool) {
        clock += dt
        stillFor = moved ? 0 : stillFor + dt
        if let age = patAge { patAge = age + dt > 1.3 ? nil : age + dt }
    }

    func keep(in bounds: CGRect) {
        position.x = min(max(position.x, bounds.minX + spriteSize / 2), bounds.maxX - spriteSize / 2)
        position.y = min(max(position.y, bounds.minY), bounds.maxY - spriteSize)
    }

    // MARK: Drawing

    func render(speed: Double) {
        let pose: Pose
        var hop: CGFloat = 0
        switch state {
        case .walking:
            let frame = Int(clock / (0.13 / max(speed, 0.5))) % kind.walkFrames
            pose = .walk(frame)
            if !kind.rolls, frame % 2 == 1 { hop = scale }
        case .sleeping:
            pose = .sleep(Int(clock / 0.9) % 2)
        case .idle:
            if clock >= nextBlink {
                if clock > nextBlink + 0.14 { nextBlink = clock + .random(in: 2.5...5.5) }
                pose = .blink
            } else {
                pose = .idle
            }
        }

        // A pat makes the buddy jump for joy.
        if let age = patAge, age < 0.35 { hop = max(hop, scale * 3 * CGFloat(sin(age / 0.35 * .pi))) }

        let s = spriteSize
        let origin = CGPoint(x: (position.x - s / 2).rounded(), y: (position.y + hop).rounded())
        if window.frame.origin != origin { window.setFrameOrigin(origin) }

        CATransaction.begin()
        CATransaction.setDisableActions(true)
        let key = "\(pose)|\(facingRight)"
        if key != lastKey {
            sprite.contents = SpriteCache.image(kind, pose, facingRight: facingRight)
            lastKey = key
        }
        drawEffect()
        CATransaction.commit()
    }

    /// Hearts after a pat, or a sleepy "z" floating up.
    private func drawEffect() {
        let s = spriteSize, unit = scale * 0.8
        if let age = patAge {
            let t = CGFloat(age / 1.3)
            effect.contents = SpriteCache.heart
            effect.frame = CGRect(x: s / 2 - 3.5 * unit, y: s * (0.95 + 0.55 * t), width: 7 * unit, height: 6 * unit)
            effect.opacity = Float(1 - t * t)
            effect.isHidden = false
        } else if state == .sleeping {
            let t = CGFloat((clock / 1.6).truncatingRemainder(dividingBy: 1))
            effect.contents = SpriteCache.zee
            let size = 5 * unit * (0.7 + 0.5 * t)
            let x = facingRight ? s * 0.62 : s * 0.38 - size
            effect.frame = CGRect(x: x + t * unit * 2, y: s * (0.82 + 0.6 * t), width: size, height: size)
            effect.opacity = Float(sin(t * .pi))
            effect.isHidden = false
        } else {
            effect.isHidden = true
        }
    }
}
