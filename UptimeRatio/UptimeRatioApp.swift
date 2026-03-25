//
//  UptimeRatioApp.swift
//  UptimeRatio
//
//  Created by Ihor Manzii on 25.03.2026.
//

import AppKit
import SwiftUI

@main
struct UptimeRatioApp: App {
    @NSApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    init() {
        NSApplication.shared.setActivationPolicy(.accessory)
    }

    var body: some Scene {
        Settings {
            EmptyView()
        }
    }
}

final class AppDelegate: NSObject, NSApplicationDelegate {
    private let statusController = StatusBarController()

    func applicationDidFinishLaunching(_ notification: Notification) {
        statusController.start()
    }
}

@MainActor
final class StatusBarController {
    private let uptimeModel = SessionUptimeModel()
    private let statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
    private var aboutWindowController: NSWindowController?

    func start() {
        guard let button = statusItem.button else {
            return
        }

        statusItem.menu = makeMenu()

        uptimeModel.onUpdate = { [weak button] uptimeText in
            button?.title = uptimeText
        }

        button.title = uptimeModel.uptimeText
    }

    private func makeMenu() -> NSMenu {
        let menu = NSMenu()
        let userItem = NSMenuItem(title: currentUserName, action: nil, keyEquivalent: "")
        let aboutItem = NSMenuItem(title: "About UptimeRatio", action: #selector(showAbout), keyEquivalent: "")
        let quitItem = NSMenuItem(title: "Quit", action: #selector(quit), keyEquivalent: "q")

        userItem.isEnabled = false
        aboutItem.target = self
        quitItem.target = self

        menu.addItem(userItem)
        menu.addItem(.separator())
        menu.addItem(aboutItem)
        menu.addItem(.separator())
        menu.addItem(quitItem)
        return menu
    }

    private var currentUserName: String {
        let fullUserName = NSFullUserName()
        let userName = NSUserName()
        return fullUserName + " (\(userName))"
    }

    @objc private func showAbout() {
        NSApp.activate(ignoringOtherApps: true)

        if aboutWindowController == nil {
            let window = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 360, height: 340),
                styleMask: [.titled, .closable],
                backing: .buffered,
                defer: false
            )
            window.title = "About UptimeRatio"
            window.isReleasedWhenClosed = false
            window.center()
            window.contentViewController = NSHostingController(
                rootView: AboutView {
                    window.close()
                }
            )

            aboutWindowController = NSWindowController(window: window)
        }

        aboutWindowController?.showWindow(nil)
        aboutWindowController?.window?.makeKeyAndOrderFront(nil)
    }

    @objc private func quit() {
        NSApp.terminate(nil)
    }
}

private struct AboutView: View {
    let onDone: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            HStack(spacing: 12) {
                Image(systemName: "clock.badge.checkmark")
                    .font(.system(size: 28, weight: .semibold))
                    .foregroundStyle(.teal)

                VStack(alignment: .leading, spacing: 4) {
                    Text("UptimeRatio")
                        .font(.title2.weight(.semibold))

                    Text("Real-time session uptime monitor for macOS")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
            }

            Divider()

            InfoRow(title: "Version", value: VersionUtils.getAppVersion())
            InfoRow(title: "Author", value: "Ihor Manzii")

            VStack(alignment: .leading, spacing: 6) {
                Text("GitHub")
                    .font(.caption)
                    .foregroundStyle(.secondary)

                Link(
                    "github.com/ihormanzii/UptimeRatio",
                    destination: URL(string: "https://github.com/ihormanzii/UptimeRatio")!
                )
                .font(.body.monospaced())
            }

            InfoRow(title: "License", value: "MIT License")
            InfoRow(
                title: "Copyright",
                value: "Copyright © 2026 Ihor Manzii. All rights reserved."
            )

            HStack {
                Spacer()

                Button("Done") {
                    onDone()
                }
                .keyboardShortcut(.defaultAction)
            }
        }
        .padding(20)
        .frame(width: 360)
    }
}

private struct InfoRow: View {
    let title: String
    let value: String

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)

            Text(value)
                .font(.body)
        }
    }
}

private enum VersionUtils {
    static func getAppVersion() -> String {
        let shortVersion = Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String ?? "N/A"
        return "\(shortVersion)"
    }
}
