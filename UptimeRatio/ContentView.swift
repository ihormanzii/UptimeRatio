//
//  ContentView.swift
//  UptimeRatio
//
//  Created by Ihor Manzii on 25.03.2026.
//

import SwiftUI
import Foundation

@MainActor
@Observable
final class SessionUptimeModel {
    private(set) var uptimeText = "--/--/--" {
        didSet {
            onUpdate?(uptimeText)
        }
    }

    @ObservationIgnored var onUpdate: ((String) -> Void)?
    @ObservationIgnored private var refreshTimer: Timer?

    init() {
        updateUptime()
        refreshTimer = Timer.scheduledTimer(withTimeInterval: 30, repeats: true) { [weak self] _ in
            Task { @MainActor [weak self] in
                self?.updateUptime()
            }
        }
    }

    deinit {
        refreshTimer?.invalidate()
    }

    private func updateUptime() {
        let elapsedSeconds = max(0, Int(realBootElapsedTime()))
        let days = elapsedSeconds / 86_400
        let hours = (elapsedSeconds % 86_400) / 3_600
        let minutes = (elapsedSeconds % 3_600) / 60

        uptimeText = "\(days)d\(hours)h\(minutes)m"
    }

    private func realBootElapsedTime() -> TimeInterval {
        var bootTime = timeval()
        var size = MemoryLayout<timeval>.stride

        let result = withUnsafeMutablePointer(to: &bootTime) { bootTimePointer in
            bootTimePointer.withMemoryRebound(to: CChar.self, capacity: size) {
                sysctlbyname("kern.boottime", $0, &size, nil, 0)
            }
        }

        guard result == 0 else {
            return ProcessInfo.processInfo.systemUptime
        }

        return Date().timeIntervalSince1970 - TimeInterval(bootTime.tv_sec)
    }
}
