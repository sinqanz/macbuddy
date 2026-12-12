import AppKit
import Combine
import QuartzCore

/// Runs all buddies: one tick 60 times a second, moving each one and redrawing it.
final class BuddyController {
    private let settings: BuddySettings
    private(set) var buddies: [Buddy] = []
    private var timer: Timer?
    private var lastTick = CACurrentMediaTime()
    private var lastPointer = NSEvent.mouseLocation
    private var pointerStill = 0.0
    private var monitors: [Any] = []
    private var cancellables = Set<AnyCancellable>()

    init(settings: BuddySettings) {
        self.settings = settings
        sync()

        settings.objectWillChange
            .receive(on: RunLoop.main)
            .sink { [weak self] in self?.sync() }
            .store(in: &cancellables)

        // Clicking a buddy gives it a pat. The click still reaches whatever is underneath.
        if let m = NSEvent.addGlobalMonitorForEvents(matching: .leftMouseDown, handler: { [weak self] _ in
            self?.pat(at: NSEvent.mouseLocation)
        }) { monitors.append(m) }
        if let m = NSEvent.addLocalMonitorForEvents(matching: .leftMouseDown, handler: { [weak self] event in
            self?.pat(at: NSEvent.mouseLocation)
            return event
        }) { monitors.append(m) }

        let t = Timer(timeInterval: 1.0 / 60.0, repeats: true) { [weak self] _ in self?.tick() }
        RunLoop.main.add(t, forMode: .common)
        timer = t
    }

    /// Brings every buddy over to the pointer, waking up the sleepy ones.
    func callOver() {
        for buddy in buddies { buddy.pat() }
    }

    // MARK: Keeping up with the settings

    private func sync() {
        let wanted = settings.kinds
        let scale = CGFloat(settings.size)

        // Remove the ones that were deselected.
        for buddy in buddies where !wanted.contains(buddy.kind) { buddy.hide() }
        var kept = buddies.filter { wanted.contains($0.kind) }

        // Add the new ones next to the pointer, in the chosen order.
        var result: [Buddy] = []
        for (i, kind) in wanted.enumerated() {
            if let i = kept.firstIndex(where: { $0.kind == kind }) {
                result.append(kept.remove(at: i))
            } else {
                let p = NSEvent.mouseLocation
                let spawn = CGPoint(x: p.x - CGFloat(i + 1) * 16 * scale, y: p.y - 16 * scale * 1.2)
                result.append(Buddy(kind: kind, at: spawn, scale: scale))
            }
        }
        buddies = result
        for buddy in buddies {
            buddy.setScale(scale)
            settings.isVisible ? buddy.show() : buddy.hide()
        }
    }

    private func pat(at point: CGPoint) {
        guard settings.isVisible else { return }
        for buddy in buddies where buddy.frameOnScreen.insetBy(dx: -2, dy: -2).contains(point) {
            buddy.pat()
        }
    }

    // MARK: The tick

    private func tick() {
        let now = CACurrentMediaTime()
        let dt = min(now - lastTick, 1.0 / 20.0)
        lastTick = now
        guard settings.isVisible, !buddies.isEmpty else { return }

        let pointer = NSEvent.mouseLocation
        if hypot(pointer.x - lastPointer.x, pointer.y - lastPointer.y) > 0.5 {
            pointerStill = 0
            lastPointer = pointer
        } else {
            pointerStill += dt
        }

        let bounds = NSScreen.screens.reduce(CGRect.null) { $0.union($1.frame) }
        let speed = CGFloat(180 * settings.speed)

        for (i, buddy) in buddies.enumerated() {
            let size = buddy.spriteSize
            switch settings.mode {
            case .follow:
                if i == 0 || !settings.lineUp {
                    // Gather around the pointer, each in its own spot when they don't line up.
                    var target = pointer
                    if !settings.lineUp, buddies.count > 1 {
                        let angle = CGFloat(i) / CGFloat(buddies.count) * 2 * .pi + .pi / 2
                        target.x += cos(angle) * size * 0.9
                        target.y += sin(angle) * size * 0.6
                    }
                    let stop = !settings.lineUp && buddies.count > 1 ? 4 : size * 0.55 + 14
                    buddy.follow(target, from: buddy.center, stop: stop, speed: speed, dt: dt,
                                 napsAllowed: settings.naps, pointerStill: pointerStill)
                } else {
                    // Line up behind the one in front.
                    let leader = buddies[i - 1]
                    buddy.follow(leader.position, from: buddy.position, stop: (size + leader.spriteSize) / 2 * 0.95,
                                 speed: speed * 1.05, dt: dt, napsAllowed: settings.naps, pointerStill: pointerStill)
                }
            case .roam:
                let screen = NSScreen.screens.first { $0.frame.contains(buddy.position) } ?? NSScreen.main
                buddy.roam(in: screen?.visibleFrame ?? bounds, speed: speed, dt: dt, napsAllowed: settings.naps)
            }
            buddy.keep(in: bounds)
            buddy.render(speed: settings.speed)
        }
    }
}
