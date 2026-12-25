import os
import ScreenCaptureKit

let captureLog = Logger(subsystem: "local.spacesbar", category: "capture")

// DESIGN: Spaces are composed from single window captures because macOS can only capture the visible Space as a whole.
@MainActor
final class DesktopCapture {
    private let pixelWidth: CGFloat
    private var windows: [CGWindowID: SCWindow] = [:]
    private var lastImages: [CGWindowID: CGImage] = [:]
    private var desktop = CGRect.null
    private var scale: CGFloat { pixelWidth / desktop.width }

    init(pixelWidth: CGFloat) { self.pixelWidth = pixelWidth }

    func reloadWindows() async throws {
        let content = try await SCShareableContent.excludingDesktopWindows(false, onScreenWindowsOnly: false)
        let foreign = content.windows.filter { $0.owningApplication?.processID != getpid() }
        windows = Dictionary(uniqueKeysWithValues: foreign.map { ($0.windowID, $0) })
        desktop = content.displays.map(\.frame).reduce(CGRect.null) { $0.union($1) }
        lastImages = lastImages.filter { windows[$0.key] != nil }
    }

    func image(of space: Int) async throws -> CGImage {
        let context = CGContext(
            data: nil, width: Int(desktop.width * scale), height: Int(desktop.height * scale), bitsPerComponent: 8,
            bytesPerRow: 0, space: CGColorSpace(name: CGColorSpace.sRGB)!,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        for window in Spaces.windowsFrontToBack(in: space).reversed().compactMap({ windows[$0] }) {
            // DESIGN: ScreenCaptureKit sporadically fails for single windows; keeping their last image avoids flicker.
            do {
                lastImages[window.windowID] = try await image(of: window)
            } catch let error as SCStreamError {
                captureLog.error("Window \(window.windowID) not refreshed: \(error)")
            }
            if let image = lastImages[window.windowID] { context.draw(image, in: thumbnailRect(window.frame)) }
        }
        return context.makeImage()!
    }

    private func image(of window: SCWindow) async throws -> CGImage {
        let configuration = SCStreamConfiguration()
        configuration.width = max(1, Int(window.frame.width * scale))
        configuration.height = max(1, Int(window.frame.height * scale))
        configuration.showsCursor = false
        configuration.ignoreShadowsSingleWindow = true
        return try await SCScreenshotManager.captureImage(
            contentFilter: SCContentFilter(desktopIndependentWindow: window), configuration: configuration)
    }

    private func thumbnailRect(_ frame: CGRect) -> CGRect {
        CGRect(
            x: (frame.minX - desktop.minX) * scale, y: (desktop.maxY - frame.maxY) * scale,
            width: frame.width * scale, height: frame.height * scale)
    }
}
