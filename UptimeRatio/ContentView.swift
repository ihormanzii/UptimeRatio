//
//  ContentView.swift
//  UptimeRatio
//
//  Created by Ihor Manzii on 25.03.2026.
//

import SwiftUI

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
        let elapsedSeconds = max(0, Int(ProcessInfo.processInfo.systemUptime))
        let days = elapsedSeconds / 86_400
        let hours = (elapsedSeconds % 86_400) / 3_600
        let minutes = (elapsedSeconds % 3_600) / 60

        uptimeText = "\(days)d\(hours)h\(minutes)m"
    }
}
