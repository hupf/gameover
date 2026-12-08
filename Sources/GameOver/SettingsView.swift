import SwiftUI

struct SettingsView: View {
    let launchAtLogin: LaunchAtLogin

    private static let repositoryURL = URL(string: "https://github.com/hupf/gameover")!
    private static let licenseURL = URL(string: "https://github.com/hupf/gameover/blob/main/LICENSE")!

    /// Full `git describe` version written by the Makefile, e.g. "1.2.0" or "1.2.0-3-gabc1234".
    private var version: String {
        Bundle.main.object(forInfoDictionaryKey: "GameOverVersion") as? String ?? "dev"
    }

    var body: some View {
        Form {
            Section("General") {
                Toggle("Start GameOver at login", isOn: Binding(
                    get: { launchAtLogin.isEnabled },
                    set: { launchAtLogin.setEnabled($0) }
                ))
                if let errorMessage = launchAtLogin.errorMessage {
                    Text(errorMessage)
                        .font(.caption)
                        .foregroundStyle(.red)
                }
            }

            Section("About") {
                HStack(spacing: 12) {
                    Image(nsImage: NSApp.applicationIconImage)
                        .resizable()
                        .frame(width: 48, height: 48)
                    VStack(alignment: .leading, spacing: 2) {
                        Text("GameOver").font(.headline)
                        Text("Version \(version)").foregroundStyle(.secondary)
                    }
                }
                Link("github.com/hupf/gameover", destination: Self.repositoryURL)
                VStack(alignment: .leading, spacing: 2) {
                    Text("Copyright © 2026 Mathis Hofer")
                    Link("Licensed under the Apache License 2.0", destination: Self.licenseURL)
                }
                .font(.caption)
            }
        }
        .formStyle(.grouped)
        .frame(width: 400)
        .fixedSize()
        .onAppear(perform: launchAtLogin.refresh)
    }
}
