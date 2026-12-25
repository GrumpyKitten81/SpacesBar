import ScreenCaptureKit

@MainActor
final class BarModel: ObservableObject {
    static let thumbnailWidth: CGFloat = 150
    @Published private(set) var spaces = Spaces.read()
    @Published private(set) var previews: [Int: CGImage] = [:]
    private let capture = DesktopCapture(pixelWidth: thumbnailWidth * 2)
    private var nextFullRefresh = ContinuousClock.now
    private var refresh: Task<Void, Error>?

    func start() {
        NSWorkspace.shared.notificationCenter.addObserver(
            self, selector: #selector(restartRefresh), name: NSWorkspace.activeSpaceDidChangeNotification, object: nil)
        restartRefresh()
    }

    func activate(_ id: Int) { Spaces.read().activate(id) }

    @objc private func restartRefresh() {
        refresh?.cancel()
        refresh = Task {
            while true {
                spaces = Spaces.read()
                previews = previews.filter { spaces.ids.contains($0.key) }
                do {
                    try await updatePreviews()
                } catch let error as SCStreamError {
                    captureLog.error("Refresh failed: \(error)")
                }
                try await Task.sleep(for: .seconds(2))
            }
        }
    }

    // DESIGN: capturing every Space on each cycle costs about a third of a CPU core, so inactive ones refresh rarely.
    private func updatePreviews() async throws {
        let isFullRefresh = ContinuousClock.now >= nextFullRefresh
        let inactive = isFullRefresh ? spaces.ids.filter { $0 != spaces.current } : []
        try await capture.reloadWindows()
        for id in [spaces.current] + inactive {
            let image = try await capture.image(of: id)
            try Task.checkCancellation()
            previews[id] = image
        }
        if isFullRefresh { nextFullRefresh = .now + .seconds(30) }
    }
}
