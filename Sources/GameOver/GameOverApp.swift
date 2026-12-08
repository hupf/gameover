import SwiftUI

@main
struct GameOverApp: App {
    private let timer = TimerModel()
    private let launchAtLogin = LaunchAtLogin()

    var body: some Scene {
        MenuBarExtra {
            ControlPanel(timer: timer)
        } label: {
            switch timer.state {
            case .idle:
                Image(nsImage: InvaderIcon.menuBar)
            case .running:
                Text(timer.remainingText).monospacedDigit()
            case .paused:
                Text("⏸ \(timer.remainingText)").monospacedDigit()
            }
        }
        .menuBarExtraStyle(.window)

        Settings {
            SettingsView(launchAtLogin: launchAtLogin)
        }
    }
}

struct ControlPanel: View {
    let timer: TimerModel
    @AppStorage("lastMinutes") private var minutes = 45
    @Environment(\.openSettings) private var openSettings

    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            HStack {
                Image(nsImage: InvaderIcon.menuBar)
                Text("GameOver").font(.headline)
                Spacer()
                if timer.state != .idle {
                    Text(timer.remainingText).monospacedDigit()
                }
            }

            #if GAMEOVER_DEBUG
            Text("DEBUG build: minutes count as seconds")
                .font(.caption)
                .foregroundStyle(.red)
            #endif

            if timer.state == .idle {
                HStack {
                    TextField("Minutes", value: $minutes, format: .number)
                        .frame(width: 56)
                        .multilineTextAlignment(.trailing)
                        .onSubmit(start)
                    Stepper("Minutes", value: $minutes, in: 1...999).labelsHidden()
                    Text("minutes")
                    Spacer()
                    Button("Start", action: start).keyboardShortcut(.defaultAction)
                }
            } else {
                HStack {
                    if timer.state == .paused {
                        Button("Resume", action: timer.resume).keyboardShortcut(.defaultAction)
                    } else {
                        Button("Pause", action: timer.pause).keyboardShortcut(.defaultAction)
                    }
                    Button("Stop", action: timer.stop)
                }
            }

            Divider()

            HStack {
                Button("Settings…", action: showSettings)
                    .keyboardShortcut(",")
                Spacer()
                Button("Quit GameOver") { NSApp.terminate(nil) }
                    .keyboardShortcut("q")
            }
        }
        .padding()
        .frame(width: 280)
    }

    private func start() {
        minutes = min(max(minutes, 1), 999)
        timer.start(minutes: minutes)
        NSApp.keyWindow?.close()
    }

    private func showSettings() {
        NSApp.keyWindow?.close()
        // As a menu bar app (no Dock icon) GameOver isn't active by default,
        // so the settings window would open behind other apps.
        NSApp.activate(ignoringOtherApps: true)
        openSettings()
    }
}
