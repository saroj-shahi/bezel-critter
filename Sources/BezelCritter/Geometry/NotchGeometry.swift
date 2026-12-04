import AppKit
import CoreGraphics

public struct NotchAnchor: Equatable, Sendable {
    public let screenFrame: CGRect
    public let notchRectInScreen: CGRect
    public let overlayFrameInScreen: CGRect
    public let hasHardwareNotch: Bool

    /// Bottom Y of the notch inside the overlay view's local coordinate system (origin bottom-left).
    public var notchBottomYInOverlay: CGFloat {
        notchRectInScreen.minY - overlayFrameInScreen.minY
    }

    /// Horizontal center of the notch inside the overlay view's local coordinate system.
    public var notchCenterXInOverlay: CGFloat {
        notchRectInScreen.midX - overlayFrameInScreen.minX
    }

    /// Usable width inside the notch from which the critter can emerge.
    public var notchWidth: CGFloat {
        notchRectInScreen.width
    }

    /// Height of the notch cutout (or virtual bezel strip on non-notched screens).
    public var notchHeight: CGFloat {
        notchRectInScreen.height
    }

    /// Computes the dynamic virtual bezel lip frame in overlay coordinates for non-notched displays.
    /// Returns `nil` on hardware-notched displays or when fully retracted (`depth <= 0`).
    public func virtualBezelLipRectInOverlay(forDepth depth: CGFloat, overlayHeight: CGFloat) -> CGRect? {
        guard !hasHardwareNotch, depth > 0.01 else { return nil }
        let t = min(1, max(0, depth / 10.0))
        // Smooth ease-out cubic so the lip extends ahead of the peeking critter and retracts cleanly.
        let eased = 1 - pow(1 - t, 3)
        let height = notchHeight * eased
        guard height > 0.5 else { return nil }

        let width = min(notchWidth, 168)
        return CGRect(
            x: notchCenterXInOverlay - width * 0.5,
            y: overlayHeight - height,
            width: width,
            height: height
        )
    }
}

public enum NotchGeometry {
    public static let defaultOverlaySize = CGSize(width: 440, height: 420)
    public static let fallbackNotchWidth: CGFloat = 180
    public static let fallbackNotchHeight: CGFloat = 24

    /// Pure geometry calculation, decoupled from `NSScreen` for unit testing.
    public static func computeAnchor(
        screenFrame: CGRect,
        safeAreaTop: CGFloat,
        auxLeft: CGRect?,
        auxRight: CGRect?,
        overlaySize: CGSize = defaultOverlaySize
    ) -> NotchAnchor {
        let hasNotch = safeAreaTop > 0
        let notchRect: CGRect

        if hasNotch {
            let notchHeight = safeAreaTop
            let leftEdge: CGFloat
            let rightEdge: CGFloat

            if let auxLeft, let auxRight, auxRight.minX > auxLeft.maxX {
                leftEdge = auxLeft.maxX
                rightEdge = auxRight.minX
            } else {
                leftEdge = screenFrame.midX - fallbackNotchWidth / 2
                rightEdge = screenFrame.midX + fallbackNotchWidth / 2
            }

            notchRect = CGRect(
                x: leftEdge,
                y: screenFrame.maxY - notchHeight,
                width: max(60, rightEdge - leftEdge),
                height: notchHeight
            )
        } else {
            notchRect = CGRect(
                x: screenFrame.midX - fallbackNotchWidth / 2,
                y: screenFrame.maxY - fallbackNotchHeight,
                width: fallbackNotchWidth,
                height: fallbackNotchHeight
            )
        }

        let clampedHeight = min(overlaySize.height, screenFrame.height)
        let clampedWidth = min(overlaySize.width, screenFrame.width)
        let overlayX = min(
            max(screenFrame.minX, notchRect.midX - clampedWidth / 2),
            screenFrame.maxX - clampedWidth
        )
        let overlayY = screenFrame.maxY - clampedHeight

        let overlayFrame = CGRect(
            x: floor(overlayX),
            y: floor(overlayY),
            width: floor(clampedWidth),
            height: floor(clampedHeight)
        )

        return NotchAnchor(
            screenFrame: screenFrame,
            notchRectInScreen: notchRect,
            overlayFrameInScreen: overlayFrame,
            hasHardwareNotch: hasNotch
        )
    }

    /// Selects the preferred display based on the user's `displayPreference`
    /// (`"auto"` = hardware-notched display first, `"active"` = current main screen, or a specific `localizedName`).
    @MainActor
    public static func resolveCurrentAnchor(displayPreference: String = "auto") -> NotchAnchor? {
        let screens = NSScreen.screens
        guard !screens.isEmpty else { return nil }

        let chosenScreen: NSScreen
        switch displayPreference {
        case "active":
            if let frontFrame = ActiveWindowInspector.frontmostWindowFrame() {
                let center = CGPoint(x: frontFrame.midX, y: frontFrame.midY)
                chosenScreen = screens.first(where: { $0.frame.contains(center) })
                    ?? screens.first(where: { $0.frame.intersects(frontFrame) })
                    ?? NSScreen.main
                    ?? screens[0]
            } else {
                chosenScreen = NSScreen.main ?? screens[0]
            }
        case "auto":
            chosenScreen = screens.first(where: { $0.safeAreaInsets.top > 0 })
                ?? NSScreen.main
                ?? screens[0]
        default:
            chosenScreen = screens.first(where: { $0.localizedName == displayPreference })
                ?? screens.first(where: { $0.safeAreaInsets.top > 0 })
                ?? NSScreen.main
                ?? screens[0]
        }

        return computeAnchor(
            screenFrame: chosenScreen.frame,
            safeAreaTop: chosenScreen.safeAreaInsets.top,
            auxLeft: chosenScreen.auxiliaryTopLeftArea,
            auxRight: chosenScreen.auxiliaryTopRightArea
        )
    }
}

public enum ActiveWindowInspector {
    /// Returns the frontmost application's main window frame in AppKit screen coordinates (bottom-left origin),
    /// if available without requiring Screen Recording permissions.
    @MainActor
    public static func frontmostWindowFrame() -> CGRect? {
        guard let frontApp = NSWorkspace.shared.frontmostApplication else { return nil }
        let pid = frontApp.processIdentifier

        guard let infoList = CGWindowListCopyWindowInfo(
            [.optionOnScreenOnly, .excludeDesktopElements],
            kCGNullWindowID
        ) as? [[String: Any]] else {
            return nil
        }

        // Primary display height is used by Quartz for global top-left coordinates.
        let primaryHeight = NSScreen.screens.first?.frame.height ?? 0
        guard primaryHeight > 0 else { return nil }

        for windowInfo in infoList {
            guard let ownerPID = windowInfo[kCGWindowOwnerPID as String] as? pid_t,
                  ownerPID == pid,
                  let layer = windowInfo[kCGWindowLayer as String] as? Int,
                  layer == 0,
                  let boundsDict = windowInfo[kCGWindowBounds as String] as? NSDictionary,
                  let quartzRect = CGRect(dictionaryRepresentation: boundsDict),
                  quartzRect.width >= 120,
                  quartzRect.height >= 80 else {
                continue
            }

            // Convert Quartz (origin top-left of primary screen) to AppKit (origin bottom-left of primary screen).
            let appKitY = primaryHeight - quartzRect.maxY
            return CGRect(
                x: quartzRect.minX,
                y: appKitY,
                width: quartzRect.width,
                height: quartzRect.height
            )
        }

        return nil
    }
}
