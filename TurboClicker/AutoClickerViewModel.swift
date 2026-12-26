import SwiftUI
import Combine

class AutoClickerViewModel: ObservableObject {
    @Published var isRunning = false
    @Published var cps: Double = 35          // clicks per second
    @Published var clickCount: Int = 0
    @Published var clickMode: ClickMode = .single
    @Published var targetPoint: CGPoint? = nil
    @Published var followTouch = true

    // Stats
    @Published var sessionClicks: Int = 0
    @Published var peakCPS: Double = 0

    private var clickTimer: DispatchSourceTimer?
    private var cpsTracker: [Date] = []

    enum ClickMode: String, CaseIterable {
        case single = "Single"
        case double = "Double"
        case hold = "Hold"
    }

    var cpsRange: ClosedRange<Double> { 1...100 }

    var intervalMicroseconds: Int {
        Int(1_000_000.0 / cps)
    }

    func toggle() {
        if isRunning {
            stop()
        } else {
            start()
        }
    }

    func start() {
        guard !isRunning else { return }
        isRunning = true
        clickCount = 0
        sessionClicks = 0
        startClickLoop()
    }

    func stop() {
        isRunning = false
        clickTimer?.cancel()
        clickTimer = nil
    }

    func reset() {
        stop()
        clickCount = 0
        sessionClicks = 0
        peakCPS = 0
        targetPoint = nil
    }

    private func startClickLoop() {
        clickTimer?.cancel()

        let timer = DispatchSource.makeTimerSource(queue: DispatchQueue.global(qos: .userInteractive))
        let interval = UInt64(intervalMicroseconds) * 1000 // nanoseconds
        timer.schedule(deadline: .now(), repeating: .nanoseconds(Int(interval)))

        timer.setEventHandler { [weak self] in
            guard let self = self, self.isRunning else { return }
            DispatchQueue.main.async {
                self.clickCount += 1
                self.sessionClicks += 1
                self.trackCPS()
            }
        }

        timer.resume()
        clickTimer = timer
    }

    func updateInterval() {
        guard isRunning else { return }
        // Restart with new interval
        startClickLoop()
    }

    private func trackCPS() {
        let now = Date()
        cpsTracker.append(now)
        // Keep only last second of clicks
        cpsTracker = cpsTracker.filter { now.timeIntervalSince($0) <= 1.0 }
        let currentCPS = Double(cpsTracker.count)
        if currentCPS > peakCPS {
            peakCPS = currentCPS
        }
    }
}
