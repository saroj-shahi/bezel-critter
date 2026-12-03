import AppKit
import Foundation

@MainActor
public final class AboutAndUpdateController {
    public static let repoURL = URL(string: "https://github.com/saroj-shahi/bezel-critter")!
    public static let latestReleaseAPIURL = URL(string: "https://api.github.com/repos/saroj-shahi/bezel-critter/releases/latest")!
    public static let releasesPageURL = URL(string: "https://github.com/saroj-shahi/bezel-critter/releases/latest")!
    public static let buyMeACoffeeURL = URL(string: "https://buymeacoffee.com/sarojshahi")!

    private var isCheckingUpdates = false

    public init() {}

    public var currentVersion: String {
        (Bundle.main.object(forInfoDictionaryKey: "CFBundleShortVersionString") as? String) ?? "1.0.0"
    }

    public func showAbout() {
        NSApp.activate(ignoringOtherApps: true)

        let alert = NSAlert()
        alert.messageText = "Bezel Critter"
        alert.informativeText = """
        Version \(currentVersion)

        Tiny realistic creatures living inside your MacBook notch.

        Created by Saroj Shahi
        Free & open source under GPL-3.0.
        """
        alert.alertStyle = .informational
        if let appIcon = NSApp.applicationIconImage {
            alert.icon = appIcon
        }

        alert.addButton(withTitle: "OK")
        alert.addButton(withTitle: "GitHub")
        alert.addButton(withTitle: "Buy Me a Coffee")

        let response = alert.runModal()
        switch response {
        case .alertSecondButtonReturn:
            NSWorkspace.shared.open(Self.repoURL)
        case .alertThirdButtonReturn:
            NSWorkspace.shared.open(Self.buyMeACoffeeURL)
        default:
            break
        }
    }

    public func openBuyMeACoffee() {
        NSWorkspace.shared.open(Self.buyMeACoffeeURL)
    }

    public func checkForUpdates() {
        guard !isCheckingUpdates else { return }
        isCheckingUpdates = true

        let localVersion = currentVersion

        Task {
            defer { self.isCheckingUpdates = false }

            do {
                var request = URLRequest(url: Self.latestReleaseAPIURL)
                request.setValue("application/vnd.github+json", forHTTPHeaderField: "Accept")
                request.setValue("BezelCritter/\(localVersion)", forHTTPHeaderField: "User-Agent")
                request.timeoutInterval = 10

                let (data, response) = try await URLSession.shared.data(for: request)
                let statusCode = (response as? HTTPURLResponse)?.statusCode ?? 0

                if statusCode == 404 {
                    self.presentInfoAlert(
                        title: "You're Up to Date",
                        message: "Bezel Critter \(localVersion) is currently the latest version."
                    )
                    return
                }

                guard statusCode == 200,
                      let json = try JSONSerialization.jsonObject(with: data) as? [String: Any],
                      let rawTag = json["tag_name"] as? String else {
                    self.presentUpdateFallbackAlert(localVersion: localVersion)
                    return
                }

                let latestVersion = rawTag.trimmingCharacters(in: CharacterSet(charactersIn: "vV "))
                let releaseURL = (json["html_url"] as? String).flatMap(URL.init(string:)) ?? Self.releasesPageURL

                if Self.isVersion(latestVersion, newerThan: localVersion) {
                    self.presentUpdateAvailableAlert(
                        localVersion: localVersion,
                        latestVersion: latestVersion,
                        releaseURL: releaseURL
                    )
                } else {
                    self.presentInfoAlert(
                        title: "You're Up to Date",
                        message: "Bezel Critter \(localVersion) is the latest release."
                    )
                }
            } catch {
                self.presentUpdateFallbackAlert(localVersion: localVersion)
            }
        }
    }

    /// Compares dot-separated semantic versions (e.g. "1.2.0" > "1.1.9").
    public nonisolated static func isVersion(_ lhs: String, newerThan rhs: String) -> Bool {
        let a = lhs.split(separator: ".").map { Int($0) ?? 0 }
        let b = rhs.split(separator: ".").map { Int($0) ?? 0 }
        let count = max(a.count, b.count)
        for i in 0..<count {
            let av = i < a.count ? a[i] : 0
            let bv = i < b.count ? b[i] : 0
            if av != bv { return av > bv }
        }
        return false
    }

    private func presentInfoAlert(title: String, message: String) {
        NSApp.activate(ignoringOtherApps: true)
        let alert = NSAlert()
        alert.messageText = title
        alert.informativeText = message
        alert.alertStyle = .informational
        if let appIcon = NSApp.applicationIconImage {
            alert.icon = appIcon
        }
        alert.addButton(withTitle: "OK")
        alert.runModal()
    }

    private func presentUpdateAvailableAlert(localVersion: String, latestVersion: String, releaseURL: URL) {
        NSApp.activate(ignoringOtherApps: true)
        let alert = NSAlert()
        alert.messageText = "Update Available: v\(latestVersion)"
        alert.informativeText = "You are running Bezel Critter \(localVersion). Version \(latestVersion) is available on GitHub."
        alert.alertStyle = .informational
        if let appIcon = NSApp.applicationIconImage {
            alert.icon = appIcon
        }
        alert.addButton(withTitle: "Download Update")
        alert.addButton(withTitle: "Later")

        if alert.runModal() == .alertFirstButtonReturn {
            NSWorkspace.shared.open(releaseURL)
        }
    }

    private func presentUpdateFallbackAlert(localVersion: String) {
        NSApp.activate(ignoringOtherApps: true)
        let alert = NSAlert()
        alert.messageText = "Could Not Check for Updates"
        alert.informativeText = "Unable to reach GitHub Releases right now (current version: \(localVersion)). You can check manually on GitHub."
        alert.alertStyle = .warning
        alert.addButton(withTitle: "Open Releases Page")
        alert.addButton(withTitle: "Cancel")

        if alert.runModal() == .alertFirstButtonReturn {
            NSWorkspace.shared.open(Self.releasesPageURL)
        }
    }
}
