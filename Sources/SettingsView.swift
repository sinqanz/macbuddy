import SwiftUI
import ServiceManagement

struct SettingsView: View {
    @ObservedObject var settings: BuddySettings
    @State private var loginEnabled = SMAppService.mainApp.status == .enabled
    @State private var loginError: String?

    private let columns = [GridItem(.adaptive(minimum: 124, maximum: 160), spacing: 12)]

    var body: some View {
        Form {
            Section {
                LazyVGrid(columns: columns, spacing: 12) {
                    ForEach(BuddyKind.all) { kind in
                        BuddyCard(kind: kind,
                                  isSelected: settings.isSelected(kind),
                                  position: settings.selected.firstIndex(of: kind.id)) {
                            withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) { settings.toggle(kind) }
                        }
                    }
                }
                .padding(.vertical, 4)
            } header: {
                Text("Your Buddies")
            } footer: {
                Text(settings.selected.isEmpty
                     ? "Pick at least one buddy to bring to your desktop."
                     : "Pick as many as you like. The numbers show the order they line up in.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section("Behavior") {
                Picker("Mode", selection: $settings.mode) {
                    ForEach(BuddyMode.allCases) { Text($0.title).tag($0) }
                }
                .pickerStyle(.segmented)

                Toggle("Line Up Behind Each Other", isOn: $settings.lineUp)
                    .disabled(settings.mode != .follow)
                Toggle("Nap When the Pointer Rests", isOn: $settings.naps)

                LabeledSlider(title: "Speed", value: $settings.speed, range: BuddySettings.speedRange,
                              low: "tortoise.fill", high: "hare.fill")
                LabeledSlider(title: "Size", value: $settings.size, range: BuddySettings.sizeRange,
                              low: "minus.magnifyingglass", high: "plus.magnifyingglass", step: 1)
            }

            Section {
                Toggle("Show Buddies", isOn: $settings.isVisible)
                Toggle("Show and Hide With ⌃⌥B", isOn: $settings.shortcut)
                if settings.shortcut && settings.shortcutTaken {
                    Text("Another app already uses Control-Option-B, so it can't be used here.")
                        .font(.caption).foregroundStyle(.secondary)
                }
                Toggle("Open at Login", isOn: Binding(get: { loginEnabled }, set: { setLaunchAtLogin($0) }))
                if let loginError {
                    Text(loginError).font(.caption).foregroundStyle(.red)
                }
            } footer: {
                Text("Click a buddy to give it a pat, or drag it to pick it up. You can open these settings any time from the menu bar.")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }

            Section {
                HStack(spacing: 16) {
                    VStack(alignment: .leading, spacing: 2) {
                        Text("MacBuddy \(Self.version)").font(.system(size: 13, weight: .semibold))
                        Text("Free and open source").font(.caption).foregroundStyle(.secondary)
                    }
                    Spacer()
                    Link("What's New", destination: URL(string: "https://github.com/sinqanz/macbuddy/blob/main/CHANGELOG.md")!)
                    Link("Report a Bug", destination: URL(string: "https://github.com/sinqanz/macbuddy/issues/new?template=bug-report.yml")!)
                    Link("GitHub", destination: URL(string: "https://github.com/sinqanz/macbuddy")!)
                }
                .font(.system(size: 13))
            }
        }
        .formStyle(.grouped)
        .frame(width: 660)
        .frame(maxHeight: Self.maxHeight)
        .fixedSize(horizontal: false, vertical: true)
    }

    /// The version from the app's Info.plist, like "1.0".
    private static var version: String {
        Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? ""
    }

    /// Never taller than the screen; below that the form scrolls.
    private static var maxHeight: CGFloat {
        max((NSScreen.main?.visibleFrame.height ?? 800) - 90, 420)
    }

    private func setLaunchAtLogin(_ on: Bool) {
        do {
            if on { try SMAppService.mainApp.register() } else { try SMAppService.mainApp.unregister() }
            loginError = nil
        } catch {
            loginError = "Couldn't change Open at Login: \(error.localizedDescription). Move MacBuddy to your Applications folder first."
        }
        loginEnabled = SMAppService.mainApp.status == .enabled
    }
}

/// A buddy you can pick: its sprite walks while you point at it.
private struct BuddyCard: View {
    let kind: BuddyKind
    let isSelected: Bool
    let position: Int?
    let toggle: () -> Void
    @State private var hovering = false

    var body: some View {
        Button(action: toggle) {
            VStack(spacing: 8) {
                SpritePreview(kind: kind, walking: hovering)
                    .frame(width: 64, height: 64)
                    .padding(.top, 6)
                Text(kind.name)
                    .font(.system(size: 13, weight: .semibold))
                Text(kind.tagline)
                    .font(.system(size: 11))
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .lineLimit(2, reservesSpace: true)
            }
            .padding(.horizontal, 10)
            .padding(.bottom, 12)
            .frame(maxWidth: .infinity)
            .background(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .fill(isSelected ? Color.accentColor.opacity(0.12) : Color.primary.opacity(hovering ? 0.07 : 0.035))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(isSelected ? Color.accentColor : Color.primary.opacity(0.08), lineWidth: isSelected ? 2 : 1)
            )
            .overlay(alignment: .topTrailing) {
                if let position {
                    Text("\(position + 1)")
                        .font(.system(size: 11, weight: .bold).monospacedDigit())
                        .foregroundStyle(.white)
                        .frame(width: 20, height: 20)
                        .background(Circle().fill(Color.accentColor))
                        .padding(8)
                        .transition(.scale.combined(with: .opacity))
                }
            }
            .scaleEffect(hovering ? 1.02 : 1)
            .contentShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
        }
        .buttonStyle(.plain)
        .onHover { hovering = $0 }
        .animation(.easeOut(duration: 0.15), value: hovering)
        .accessibilityLabel("\(kind.name), \(isSelected ? "selected" : "not selected")")
    }
}

/// The pixel sprite, animated: walking on hover, otherwise blinking now and then.
struct SpritePreview: View {
    let kind: BuddyKind
    var walking: Bool

    var body: some View {
        TimelineView(.periodic(from: .now, by: 0.13)) { context in
            let tick = Int(context.date.timeIntervalSinceReferenceDate / 0.13)
            let pose: Pose = walking ? .walk(tick % kind.walkFrames) : (tick % 34 == 0 ? .blink : .idle)
            Image(nsImage: SpriteCache.nsImage(kind, pose, scale: 4))
                .interpolation(.none)
                .resizable()
                .offset(y: walking && !kind.rolls && tick % 2 == 1 ? -2 : 0)
        }
    }
}

private struct LabeledSlider: View {
    let title: String
    @Binding var value: Double
    let range: ClosedRange<Double>
    let low: String
    let high: String
    var step: Double?

    var body: some View {
        LabeledContent(title) {
            HStack(spacing: 10) {
                Image(systemName: low).foregroundStyle(.secondary)
                if let step {
                    Slider(value: $value, in: range, step: step).labelsHidden()
                } else {
                    Slider(value: $value, in: range).labelsHidden()
                }
                Image(systemName: high).foregroundStyle(.secondary)
            }
            .frame(width: 280)
        }
    }
}
