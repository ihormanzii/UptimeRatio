//
//  ContentView.swift
//  UptimeRatio
//
//  Created by Ihor Manzii on 25.03.2026.
//

import SwiftUI
import SystemConfiguration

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
        let loginDate = currentUserLoginDate() ?? fallbackLoginDate()

        let elapsedSeconds = max(0, Int(Date().timeIntervalSince(loginDate)))
        let days = elapsedSeconds / 86_400
        let hours = (elapsedSeconds % 86_400) / 3_600
        let minutes = (elapsedSeconds % 3_600) / 60

        uptimeText = "\(days)d\(hours)h\(minutes)m"
    }

    private func currentUserLoginDate() -> Date? {
        guard let currentUser = consoleUsername() else {
            return nil
        }

        setutxent()
        defer { endutxent() }

        var newestLogin: Date?

        while let entryPointer = getutxent() {
            let entry = entryPointer.pointee

            guard entry.ut_type == USER_PROCESS else {
                continue
            }

            let username = withUnsafePointer(to: entry.ut_user) { pointer in
                pointer.withMemoryRebound(to: CChar.self, capacity: Int(_UTX_USERSIZE)) {
                    String(cString: $0)
                }
            }

            guard username == currentUser else {
                continue
            }

            let loginDate = Date(timeIntervalSince1970: TimeInterval(entry.ut_tv.tv_sec))
            if newestLogin == nil || loginDate > newestLogin! {
                newestLogin = loginDate
            }
        }

        return newestLogin
    }

    private func consoleUsername() -> String? {
        var uid: uid_t = 0
        var gid: gid_t = 0

        guard let cfUser = SCDynamicStoreCopyConsoleUser(nil, &uid, &gid) else {
            return nil
        }

        let username = cfUser as String
        guard username != "loginwindow" else {
            return nil
        }

        return username
    }

    private func fallbackLoginDate() -> Date {
        Date(timeIntervalSinceNow: -ProcessInfo.processInfo.systemUptime)
    }
}
