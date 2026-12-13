import AppKit
import Combine

enum BuddyMode: String, CaseIterable, Identifiable {
    case follow, roam

    var id: String { rawValue }

    var title: String {
        switch self {
        case .follow: return "Follow the Pointer"
        case .roam: return "Roam Freely"
        }
    }
}

final class BuddySettings: ObservableObject {
    private let defaults: UserDefaults

    @Published var isVisible: Bool { didSet { defaults.set(isVisible, forKey: Keys.visible) } }
    /// The chosen buddies, in the order they line up.
    @Published var selected: [String] { didSet { defaults.set(selected, forKey: Keys.selected) } }
    @Published var mode: BuddyMode { didSet { defaults.set(mode.rawValue, forKey: Keys.mode) } }
    @Published var lineUp: Bool { didSet { defaults.set(lineUp, forKey: Keys.lineUp) } }
    /// 0.5 is a stroll, 2 is a sprint.
    @Published var speed: Double { didSet { defaults.set(speed, forKey: Keys.speed) } }
    /// How many points one pixel of a buddy takes up.
    @Published var size: Double { didSet { defaults.set(size, forKey: Keys.size) } }
    @Published var naps: Bool { didSet { defaults.set(naps, forKey: Keys.naps) } }
    /// Control-Option-B shows and hides the buddies from any app.
    @Published var shortcut: Bool { didSet { defaults.set(shortcut, forKey: Keys.shortcut) } }
    /// True when another app already uses Control-Option-B. Not saved.
    @Published var shortcutTaken = false

    let isFirstLaunch: Bool

    private enum Keys {
        static let visible = "isVisible", selected = "selectedBuddies", mode = "mode", lineUp = "lineUp"
        static let speed = "speed", size = "size", naps = "naps", shortcut = "shortcut"
    }

    static let speedRange = 0.5...2.0
    static let sizeRange = 2.0...6.0

    init(defaults d: UserDefaults = .standard) {
        defaults = d
        isFirstLaunch = d.object(forKey: Keys.selected) == nil
        isVisible = d.object(forKey: Keys.visible) as? Bool ?? true
        let saved = d.array(forKey: Keys.selected) as? [String] ?? ["bondi"]
        let known = saved.filter { BuddyKind.named($0) != nil }
        // Buddies from an older version that no longer exist make way for Bondi.
        selected = known.isEmpty && !saved.isEmpty ? ["bondi"] : known
        mode = d.string(forKey: Keys.mode).flatMap(BuddyMode.init(rawValue:)) ?? .follow
        lineUp = d.object(forKey: Keys.lineUp) as? Bool ?? true
        speed = min(max(d.object(forKey: Keys.speed) as? Double ?? 1.0, Self.speedRange.lowerBound), Self.speedRange.upperBound)
        size = min(max(d.object(forKey: Keys.size) as? Double ?? 3.0, Self.sizeRange.lowerBound), Self.sizeRange.upperBound)
        naps = d.object(forKey: Keys.naps) as? Bool ?? true
        shortcut = d.object(forKey: Keys.shortcut) as? Bool ?? true
    }

    var kinds: [BuddyKind] { selected.compactMap(BuddyKind.named) }

    func isSelected(_ kind: BuddyKind) -> Bool { selected.contains(kind.id) }

    func toggle(_ kind: BuddyKind) {
        if let i = selected.firstIndex(of: kind.id) {
            selected.remove(at: i)
        } else {
            selected.append(kind.id)
        }
    }
}
