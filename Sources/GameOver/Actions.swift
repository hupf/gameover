import AppKit

enum Actions {
    private static let warningSound: NSSound? = Bundle.main
        .url(forResource: "invader", withExtension: "wav")
        .flatMap { NSSound(contentsOf: $0, byReference: true) }

    static func playWarning() {
        if let warningSound {
            warningSound.stop()
            warningSound.play()
        } else {
            // Running outside the .app bundle (e.g. `swift run`)
            NSSound(named: "Glass")?.play()
        }
    }

    /// Turns the display off. This locks the screen if "Require password after
    /// screen saver begins or display is turned off" is set to "Immediately".
    static func lockScreen() {
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/pmset")
        process.arguments = ["displaysleepnow"]
        do {
            try process.run()
        } catch {
            NSLog("GameOver: failed to run pmset: \(error)")
        }
    }
}
