import AppKit

struct ScreenMetrics: Equatable {
    let available: CGSize
    let desktopAspectRatio: CGFloat

    @MainActor
    init(available: CGSize) {
        let desktop = NSScreen.screens.map(\.frame).reduce(CGRect.null) { $0.union($1) }
        self.available = available
        desktopAspectRatio = desktop.width / desktop.height
    }
}

struct BarLayout: Equatable {
    static let padding: CGFloat = 10
    static let spacing: CGFloat = 8
    static let controlSpacing: CGFloat = 4
    static let minimumPreviewWidth: CGFloat = 60
    private static let controlThickness: CGFloat = 28
    private static let minimumHandleLength: CGFloat = 20
    private static let numberTile = CGSize(width: 32, height: 32)

    let isVertical: Bool
    let areControlsStackedVertically: Bool
    let tile: CGSize
    let handle: CGSize
    let settingsButton: CGSize
    let bar: CGSize
    private(set) var maximumPreviewWidth: CGFloat

    init(settings: BarSettings, spaceCount: Int, screen: ScreenMetrics) {
        let shared = BarLayout(settings: settings, spaceCount: spaceCount, screen: screen, controlsInLine: false)
        let handleLength = shared.isVertical ? shared.handle.width : shared.handle.height
        guard handleLength < Self.minimumHandleLength else { self = shared; return }
        self = BarLayout(settings: settings, spaceCount: spaceCount, screen: screen, controlsInLine: true)
        maximumPreviewWidth = shared.maximumPreviewWidth
    }

    // DESIGN: the settings button shortens the drag handle; bars too thin for both place it next to the handle instead.
    private init(settings: BarSettings, spaceCount: Int, screen: ScreenMetrics, controlsInLine: Bool) {
        isVertical = settings.isVertical
        areControlsStackedVertically = isVertical == controlsInLine
        let count = CGFloat(spaceCount)
        let extraControl = Self.controlThickness + Self.controlSpacing
        let fixedLength = 2 * Self.padding + Self.controlThickness + count * Self.spacing
            + (controlsInLine ? extraControl : 0)
        let ratio = screen.desktopAspectRatio
        maximumPreviewWidth = isVertical
            ? min((screen.available.height - fixedLength) / count * ratio, screen.available.width - 2 * Self.padding)
            : min((screen.available.width - fixedLength) / count, (screen.available.height - 2 * Self.padding) * ratio)
        let previewWidth = min(settings.previewWidth, maximumPreviewWidth)
        tile = settings.showsPreviews ? CGSize(width: previewWidth, height: previewWidth / ratio) : Self.numberTile

        let thickness = isVertical ? tile.width : tile.height
        func control(length: CGFloat) -> CGSize {
            settings.isVertical
                ? CGSize(width: length, height: Self.controlThickness) : CGSize(width: Self.controlThickness, height: length)
        }
        handle = control(length: controlsInLine ? thickness : thickness - extraControl)
        settingsButton = control(length: controlsInLine ? thickness : Self.controlThickness)
        bar = isVertical
            ? CGSize(width: tile.width + 2 * Self.padding, height: fixedLength + count * tile.height)
            : CGSize(width: fixedLength + count * tile.width, height: tile.height + 2 * Self.padding)
    }
}
