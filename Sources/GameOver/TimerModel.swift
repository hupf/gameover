import Foundation
import Observation

@MainActor
@Observable
final class TimerModel {
    enum State { case idle, running, paused }

    #if GAMEOVER_DEBUG
    /// Debug builds count "minutes" as seconds to test the full cycle quickly.
    static let secondsPerMinute: TimeInterval = 1
    static let warningLead: TimeInterval = 10
    #else
    static let secondsPerMinute: TimeInterval = 60
    static let warningLead: TimeInterval = 5 * 60
    #endif

    private(set) var state: State = .idle
    private(set) var remaining: TimeInterval = 0

    // The countdown is derived from the end date (instead of decrementing a
    // counter), so it stays correct when the Mac sleeps or the app is napping.
    @ObservationIgnored private var endDate: Date?
    @ObservationIgnored private var warned = false
    @ObservationIgnored private var ticker: Timer?

    var remainingText: String {
        let total = Int(remaining.rounded(.up))
        let (hours, minutes, seconds) = (total / 3600, total / 60 % 60, total % 60)
        return hours > 0
            ? String(format: "%d:%02d:%02d", hours, minutes, seconds)
            : String(format: "%02d:%02d", minutes, seconds)
    }

    func start(minutes: Int) {
        let duration = TimeInterval(minutes) * Self.secondsPerMinute
        // Timers shorter than the warning lead get no warning.
        warned = duration <= Self.warningLead
        run(for: duration)
    }

    func pause() {
        guard state == .running else { return }
        tick()
        guard state == .running else { return }
        stopTicker()
        state = .paused
    }

    func resume() {
        guard state == .paused else { return }
        run(for: remaining)
    }

    func stop() {
        stopTicker()
        remaining = 0
        state = .idle
    }

    private func run(for duration: TimeInterval) {
        stopTicker()
        endDate = Date().addingTimeInterval(duration)
        remaining = duration
        state = .running

        let ticker = Timer(timeInterval: 0.5, repeats: true) { [weak self] _ in
            MainActor.assumeIsolated { self?.tick() }
        }
        ticker.tolerance = 0.1
        // .common keeps the timer firing while the menu bar popover is open.
        RunLoop.main.add(ticker, forMode: .common)
        self.ticker = ticker
    }

    private func stopTicker() {
        ticker?.invalidate()
        ticker = nil
        endDate = nil
    }

    private func tick() {
        guard let endDate else { return }
        remaining = max(0, endDate.timeIntervalSinceNow)

        if !warned && remaining <= Self.warningLead {
            warned = true
            Actions.playWarning()
        }
        if remaining <= 0 {
            stop()
            Actions.lockScreen()
        }
    }
}
