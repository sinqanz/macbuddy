import AppKit
import Carbon.HIToolbox
import Combine
import SwiftUI

final class AppDelegate: NSObject, NSApplicationDelegate, NSMenuDelegate {
    private let settings = BuddySettings()
    private var controller: BuddyController?
    private var statusItem: NSStatusItem?
    private var settingsWindow: NSWindow?
    private var showItem: NSMenuItem?
    private var hotKey: HotKey?
    private var cancellables = Set<AnyCancellable>()

    func applicationDidFinishLaunching(_ notification: Notification) {
        installMainMenu()
        controller = BuddyController(settings: settings)
        installStatusItem()
        settings.$shortcut.sink { [weak self] on in self?.setShortcut(on) }.store(in: &cancellables)
        if settings.isFirstLaunch { openSettings() }
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        openSettings()
        return true
    }

    // MARK: Menu bar

    private func installStatusItem() {
        let item = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        item.button?.image = Artwork.statusIcon()
        item.button?.toolTip = "MacBuddy"

        let menu = NSMenu()
        menu.delegate = self
        let show = NSMenuItem(title: "Show Buddies", action: #selector(toggleVisible), keyEquivalent: "")
        show.target = self
        menu.addItem(show)
        showItem = show
        let pat = NSMenuItem(title: "Pat Everyone", action: #selector(patEveryone), keyEquivalent: "")
        pat.target = self
        menu.addItem(pat)
        menu.addItem(.separator())
        let prefs = NSMenuItem(title: "Settings…", action: #selector(openSettings), keyEquivalent: ",")
        prefs.target = self
        menu.addItem(prefs)
        menu.addItem(.separator())
        menu.addItem(NSMenuItem(title: "Quit MacBuddy", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
        item.menu = menu
        statusItem = item
    }

    func menuWillOpen(_ menu: NSMenu) {
        showItem?.state = settings.isVisible ? .on : .off
        // Show the shortcut next to the item while it's on.
        showItem?.keyEquivalent = settings.shortcut && !settings.shortcutTaken ? "b" : ""
        showItem?.keyEquivalentModifierMask = [.control, .option]
    }

    private func setShortcut(_ on: Bool) {
        guard on != (hotKey != nil) else { return }
        hotKey = nil
        guard on else { settings.shortcutTaken = false; return }
        let key = HotKey(keyCode: kVK_ANSI_B, modifiers: controlKey | optionKey, id: 1) { [weak self] in
            self?.settings.isVisible.toggle()
        }
        settings.shortcutTaken = !key.isRegistered
        hotKey = key.isRegistered ? key : nil
    }

    @objc private func toggleVisible() { settings.isVisible.toggle() }
    @objc private func patEveryone() { controller?.callOver() }

    @objc func openSettings() {
        if settingsWindow == nil {
            let host = NSHostingController(rootView: SettingsView(settings: settings))
            let window = NSWindow(contentViewController: host)
            window.title = "MacBuddy"
            window.styleMask = [.titled, .closable, .miniaturizable]
            window.isReleasedWhenClosed = false
            window.center()
            settingsWindow = window
        }
        NSApp.activate(ignoringOtherApps: true)
        settingsWindow?.makeKeyAndOrderFront(nil)
    }

    // A minimal main menu so ⌘W and ⌘Q work in the settings window.
    private func installMainMenu() {
        let main = NSMenu()
        let appItem = NSMenuItem()
        let appMenu = NSMenu()
        appMenu.addItem(NSMenuItem(title: "Quit MacBuddy", action: #selector(NSApplication.terminate(_:)), keyEquivalent: "q"))
        appItem.submenu = appMenu
        main.addItem(appItem)
        let windowItem = NSMenuItem()
        let windowMenu = NSMenu(title: "Window")
        windowMenu.addItem(NSMenuItem(title: "Close Window", action: #selector(NSWindow.performClose(_:)), keyEquivalent: "w"))
        windowItem.submenu = windowMenu
        main.addItem(windowItem)
        NSApp.mainMenu = main
    }
}

// MARK: - Command line helpers (used by build.sh and for the README images)

let arguments = CommandLine.arguments
func argument(after flag: String) -> String? {
    guard let i = arguments.firstIndex(of: flag), i + 1 < arguments.count else { return nil }
    return arguments[i + 1]
}

if arguments.contains("--check-sprites") {
    let problems = BuddyKind.spriteProblems()
    print(problems.isEmpty ? "All sprites look right." : problems.joined(separator: "\n"))
    exit(problems.isEmpty ? 0 : 1)
}
if let path = argument(after: "--render-icon") {
    Artwork.writeAppIcon(to: URL(fileURLWithPath: path))
    exit(0)
}
if let folder = argument(after: "--render-sprites") {
    Artwork.writeSprites(to: URL(fileURLWithPath: folder))
    exit(0)
}

let app = NSApplication.shared
let delegate = AppDelegate()
app.delegate = delegate
app.setActivationPolicy(.accessory)
app.run()
