import Foundation
import ServiceManagement

@MainActor
public final class LaunchAtLoginManager {
    public static let shared = LaunchAtLoginManager()

    /// Cached status so reading it on the main thread (e.g., during launch or menu opening)
    /// never blocks on synchronous `SMAppService` XPC calls.
    public private(set) var isEnabled: Bool = false

    private init() {}

    /// Refreshes the cached status off the main thread.
    public func refreshStatusAsync(onUpdate: (@MainActor () -> Void)? = nil) {
        Task.detached(priority: .utility) {
            let enabled = SMAppService.mainApp.status == .enabled
            await MainActor.run {
                self.isEnabled = enabled
                onUpdate?()
            }
        }
    }

    /// Toggles Launch at Login off the main thread via `SMAppService.mainApp`.
    public func setEnabled(_ enabled: Bool, onComplete: (@MainActor (Bool) -> Void)? = nil) {
        self.isEnabled = enabled
        Task.detached(priority: .userInitiated) {
            let result: Bool
            do {
                if enabled {
                    if SMAppService.mainApp.status != .enabled {
                        try SMAppService.mainApp.register()
                    }
                } else {
                    if SMAppService.mainApp.status == .enabled {
                        try await SMAppService.mainApp.unregister()
                    }
                }
                result = SMAppService.mainApp.status == .enabled
            } catch {
                result = SMAppService.mainApp.status == .enabled
            }
            await MainActor.run {
                self.isEnabled = result
                onComplete?(result)
            }
        }
    }
}
