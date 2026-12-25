import ScreenCaptureKit

@MainActor
final class BarModel: ObservableObject {
    @Published var settings: BarSettings { didSet { applySettings(replacing: oldValue) } }
    @Published private(set) var layout: BarLayout
    @Published private(set) var spaces: Spaces { didSet { updateLayout() } }
    @Published private(set) var previews: [Int: CGImage] = [:]
    var screen: ScreenMetrics { didSet { updateLayout() } }
    private let capture = DesktopCapture()
    private var nextFullRefresh = ContinuousClock.now
    private var refresh: Task<Void, Error>?
    private var bar: NSWindow!

    init(settings: BarSettings, screen: ScreenMetrics) {
        let spaces = Spaces.read()
        self.settings = settings
        self.spaces = spaces
        self.screen = screen
        layout = BarLayout(settings: settings, spaceCount: spaces.ids.count, screen: screen)
    }

    func start(bar: NSWindow) {
        self.bar = bar
        NSWorkspace.shared.notificationCenter.addObserver(
            self, selector: #selector(readSpaces), name: NSWorkspace.activeSpaceDidChangeNotification, object: nil)
        restartRefresh()
    }

    func activate(_ id: Int) { Spaces.read().activate(id) }

    private func applySettings(replacing old: BarSettings) {
        settings.save()
        updateLayout()
        if settings.showsPreviews != old.showsPreviews {
            previews = [:]
            restartRefresh()
        }
    }

    private func updateLayout() {
        let updated = BarLayout(settings: settings, spaceCount: spaces.ids.count, screen: screen)
        guard updated != layout else { return }
        if updated.tile != layout.tile { nextFullRefresh = .now }
        layout = updated
    }

    @objc private func readSpaces() { spaces = Spaces.read() }

    private func restartRefresh() {
        refresh?.cancel()
        refresh = Task {
            while true {
                readSpaces()
                if settings.showsPreviews {
                    do {
                        try await updatePreviews()
                    } catch let error as SCStreamError {
                        captureLog.error("Refresh failed: \(error)")
                    }
                }
                try await Task.sleep(for: .seconds(2))
            }
        }
    }

    // DESIGN: capturing every Space on each cycle costs about a third of a CPU core, so inactive ones refresh rarely.
    private func updatePreviews() async throws {
        let tile = layout.tile
        let isFullRefresh = ContinuousClock.now >= nextFullRefresh
        let inactive = isFullRefresh ? spaces.ids.filter { $0 != spaces.current } : []
        previews = previews.filter { spaces.ids.contains($0.key) }
        guard try await capture.reload(pixelWidth: tile.width * 2, bar: bar) else { return }
        for id in [spaces.current] + inactive {
            let image = try await capture.image(of: id)
            try Task.checkCancellation()
            previews[id] = image
        }
        if isFullRefresh && tile == layout.tile { nextFullRefresh = .now + .seconds(30) }
    }
}
