import Foundation
import Observation
import ServiceManagement

/// Registers the app as a login item via `SMAppService`. The registration
/// points to the app's current location, so install it first (`make install`).
@MainActor
@Observable
final class LaunchAtLogin {
    private(set) var isEnabled = false
    private(set) var errorMessage: String?

    init() {
        refresh()
    }

    /// Re-reads the status, which may have changed in System Settings › Login Items.
    func refresh() {
        isEnabled = SMAppService.mainApp.status == .enabled
    }

    func setEnabled(_ enabled: Bool) {
        errorMessage = nil
        do {
            if enabled {
                try SMAppService.mainApp.register()
            } else {
                try SMAppService.mainApp.unregister()
            }
        } catch {
            errorMessage = error.localizedDescription
        }
        refresh()
        if enabled && SMAppService.mainApp.status == .requiresApproval {
            errorMessage = "Allow GameOver in System Settings › General › Login Items."
        }
    }
}
