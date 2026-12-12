import AppKit
import QuartzCore

/// A small borderless window that carries one buddy around. It only catches the mouse while the
/// pointer is right on the buddy; everywhere else clicks go straight through.
final class BuddyWindow: NSPanel {
    init() {
        super.init(contentRect: NSRect(x: 0, y: 0, width: 72, height: 108),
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

/// Passes clicks and drags on the buddy to whoever is listening.
final class BuddyView: NSView {
    var onDown: (() -> Void)?
    var onDrag: (() -> Void)?
    var onUp: (() -> Void)?

    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
    override func mouseDown(with event: NSEvent) { onDown?() }
    override func mouseDragged(with event: NSEvent) { onDrag?() }
    override func mouseUp(with event: NSEvent) { onUp?() }
}

/// One buddy on the desktop: where it is, what it's doing and how it looks right now.
final class Buddy {
    enum State: Equatable { case idle, walking, sleeping, lifted, parachuting, jetpacking }

    let kind: BuddyKind
    let window = BuddyWindow()
    private let view = BuddyView()
    private let sprite = CALayer()
    private let effect = CALayer()

    /// Where the feet are: the bottom centre of the body, in screen coordinates.
    var position: CGPoint
    private(set) var state: State = .idle
    private(set) var facingRight = true
    private var scale: CGFloat = 3
    private var clock = 0.0
    private var stillFor = 0.0
    private var nextBlink = Double.random(in: 2...5)
    private var patAge: Double?
    private var cheerAge: Double?
    private var lastKey = ""

    // Being carried around
    private var home: CGPoint = .zero
    private var pressedAt: CGPoint?
    private var flightAge = 0.0

    // Roaming
    private var wanderTarget: CGPoint?
    private var wanderPause = 0.0
    private var napLeft = 0.0

    init(kind: BuddyKind, at position: CGPoint, scale: CGFloat) {
        self.kind = kind
        self.position = position
        let root = CALayer()
        view.layer = root
        view.wantsLayer = true
        window.contentView = view
        for layer in [sprite, effect] {
            layer.magnificationFilter = .nearest
            layer.minificationFilter = .nearest
            layer.actions = ["contents": NSNull(), "position": NSNull(), "bounds": NSNull(), "opacity": NSNull(), "hidden": NSNull()]
            root.addSublayer(layer)
        }
        // A soft shadow keeps buddies readable on any wallpaper.
        sprite.shadowColor = NSColor.black.cgColor
        sprite.shadowOpacity = 0.28
        sprite.shadowOffset = CGSize(width: 0, height: -1)

        view.onDown = { [weak self] in self?.pressedAt = NSEvent.mouseLocation }
        view.onDrag = { [weak self] in self?.dragged() }
        view.onUp = { [weak self] in self?.released() }
        setScale(scale)
    }

    /// The body is 16 pixels wide and tall; the canvas around it has room for arms, a parachute and flames.
    var bodySize: CGFloat { 16 * scale }

    /// The middle of the body, used to measure how far away the pointer is.
    var center: CGPoint { CGPoint(x: position.x, y: position.y + bodySize / 2) }

    var bodyFrame: CGRect { CGRect(x: position.x - bodySize / 2, y: position.y, width: bodySize, height: bodySize) }

    var isBusy: Bool { [.lifted, .parachuting, .jetpacking].contains(state) }

    func setScale(_ newScale: CGFloat) {
        // Always lay out the first time, even when the size matches the default.
        guard newScale != scale || sprite.bounds.width == 0 else { return }
        scale = newScale
        let w = CGFloat(Canvas.width) * scale, h = CGFloat(Canvas.height) * scale
        window.setContentSize(NSSize(width: w, height: h))
        CATransaction.begin(); CATransaction.setDisableActions(true)
        sprite.frame = CGRect(x: 0, y: 0, width: w, height: h)
        sprite.shadowRadius = max(1, scale * 0.7)
        CATransaction.commit()
        lastKey = ""
    }

    func show() { window.orderFrontRegardless() }
    func hide() { window.orderOut(nil) }

    /// Lets the window catch the mouse only while the pointer is on the buddy.
    func updateMouse(pointer: CGPoint) {
        let catchMouse = state == .lifted || bodyFrame.insetBy(dx: -2, dy: -2).contains(pointer)
        if window.ignoresMouseEvents == catchMouse { window.ignoresMouseEvents = !catchMouse }
    }

    func pat() {
        patAge = 0
        if !isBusy { state = .idle }
        stillFor = 0
        napLeft = 0
    }

    // MARK: Picking up and letting go

    private func dragged() {
        let p = NSEvent.mouseLocation
        if state != .lifted {
            guard let start = pressedAt, hypot(p.x - start.x, p.y - start.y) > 4 else { return }
            if state != .parachuting && state != .jetpacking { home = position }
            state = .lifted
            flightAge = 0
            patAge = nil
            NSCursor.closedHand.push()
        }
        hang(from: p)
        render(speed: 1)
    }

    private func released() {
        defer { pressedAt = nil }
        guard state == .lifted else {
            pat()
            return
        }
        NSCursor.pop()
        flightAge = 0
        // Falling back down? Parachute. Back up or far across? Jetpack.
        state = home.y < position.y - 8 ? .parachuting : .jetpacking
    }

    /// While carried, the buddy hangs from the pointer by its head.
    func hang(from pointer: CGPoint) {
        position = CGPoint(x: pointer.x, y: pointer.y - bodySize + scale * 2)
    }

    /// Keeps the flailing going while it's being carried.
    func carried(dt: Double) {
        clock += dt
        tickEffects(dt)
    }

    /// Flies back home after being dropped.
    func fly(dt: Double) {
        flightAge += dt
        clock += dt
        let dx = home.x - position.x, dy = home.y - position.y
        let distance = (dx * dx + dy * dy).squareRoot()
        switch state {
        case .parachuting:
            let fall = min(CGFloat(80 * dt), max(position.y - home.y, 0))
            position.y -= fall
            let drift = min(CGFloat(70 * dt), abs(dx))
            position.x += dx > 0 ? drift : -drift
            if position.y - home.y < 0.5, abs(dx) < 1 { land() }
        case .jetpacking:
            // Lift off gently, zoom across, slow down for the landing.
            let ramp = CGFloat(min(flightAge / 0.35, 1))
            let speed = max(60, min(420, distance * 4)) * ramp
            let step = min(speed * CGFloat(dt), distance)
            if distance > 0.5 {
                position.x += dx / distance * step
                position.y += dy / distance * step
                if abs(dx) > 2 { facingRight = dx > 0 }
            }
            if distance < 1 { land() }
        default:
            break
        }
    }

    private func land() {
        position = home
        state = .idle
        stillFor = 0
        cheerAge = 0
    }

    // MARK: Moving on its own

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
            let inset = area.insetBy(dx: bodySize, dy: bodySize)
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
        tickEffects(dt)
    }

    func tickEffects(_ dt: Double) {
        if let age = patAge { patAge = age + dt > 1.3 ? nil : age + dt }
        if let age = cheerAge { cheerAge = age + dt > 0.5 ? nil : age + dt }
    }

    func keep(in bounds: CGRect) {
        guard state != .lifted else { return }
        position.x = min(max(position.x, bounds.minX + bodySize / 2), bounds.maxX - bodySize / 2)
        position.y = min(max(position.y, bounds.minY), bounds.maxY - bodySize)
    }

    // MARK: Drawing

    func render(speed: Double) {
        let pose: Pose
        var hop: CGFloat = 0, sway: CGFloat = 0
        switch state {
        case .walking:
            let frame = Int(clock / (0.13 / max(speed, 0.5))) % kind.walkFrames
            pose = .walk(frame)
            if !kind.rolls, frame % 2 == 1 { hop = scale }
        case .sleeping:
            pose = .sleep(Int(clock / 0.9) % 2)
        case .lifted:
            pose = .lifted(Int(clock / 0.09) % 2)
        case .parachuting:
            pose = .parachute
            sway = CGFloat(sin(flightAge * 2.6)) * scale * 1.5
        case .jetpacking:
            pose = .jetpack(Int(clock / 0.06) % 2)
        case .idle:
            if patAge != nil || cheerAge != nil {
                pose = .happy
            } else if clock >= nextBlink {
                if clock > nextBlink + 0.14 { nextBlink = clock + .random(in: 2.5...5.5) }
                pose = .blink
            } else {
                pose = .idle
            }
        }

        // A pat or a landing makes the buddy jump for joy.
        for age in [patAge, cheerAge].compactMap({ $0 }) where age < 0.35 {
            hop = max(hop, scale * 3 * CGFloat(sin(age / 0.35 * .pi)))
        }

        let w = CGFloat(Canvas.width) * scale
        let origin = CGPoint(x: (position.x - w / 2 + sway).rounded(), y: (position.y + hop).rounded())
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

    /// Hearts after a pat, or a sleepy "z" floating up, just above the head.
    private func drawEffect() {
        let w = CGFloat(Canvas.width) * scale, head = bodySize, unit = scale * 0.8
        if let age = patAge {
            let t = CGFloat(age / 1.3)
            effect.contents = SpriteCache.heart
            effect.frame = CGRect(x: w / 2 - 3.5 * unit, y: head * (0.95 + 0.55 * t), width: 7 * unit, height: 6 * unit)
            effect.opacity = Float(1 - t * t)
            effect.isHidden = false
        } else if state == .sleeping {
            let t = CGFloat((clock / 1.6).truncatingRemainder(dividingBy: 1))
            effect.contents = SpriteCache.zee
            let size = 5 * unit * (0.7 + 0.5 * t)
            let x = facingRight ? w / 2 + head * 0.12 : w / 2 - head * 0.12 - size
            effect.frame = CGRect(x: x + t * unit * 2, y: head * (0.82 + 0.6 * t), width: size, height: size)
            effect.opacity = Float(sin(t * .pi))
            effect.isHidden = false
        } else {
            effect.isHidden = true
        }
    }
}
