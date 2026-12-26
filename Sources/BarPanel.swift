import Combine
import SwiftUI

final class BarPanel: NSPanel {
    private let model: BarModel
    private var layoutChanges: AnyCancellable?

    init(model: BarModel, openSettings: @escaping () -> Void) {
        self.model = model
        super.init(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        let host = NSHostingController(rootView: BarView(model: model, openSettings: openSettings))
        host.sizingOptions = []
        contentViewController = host
        level = .floating
        collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary]
        hidesOnDeactivate = false
        backgroundColor = .clear
        isOpaque = false
        setContentSize(model.layout.bar)
        center()
        setFrameAutosaveName("SpacesBar")
        updateScreen()
        // DESIGN: @Published emits before storing, so resizing synchronously would redraw the previous layout.
        layoutChanges = model.$layout.map(\.bar).removeDuplicates().receive(on: DispatchQueue.main)
            .sink { [unowned self] in resize(to: $0) }
        for name in [NSWindow.didChangeScreenNotification, NSApplication.didChangeScreenParametersNotification] {
            NotificationCenter.default.addObserver(self, selector: #selector(updateScreen), name: name, object: nil)
        }
    }

    // DESIGN: nil while no display is active, e.g. during display sleep; the bar then keeps its layout and position.
    private var visibleFrame: CGRect? {
        func overlap(_ screen: NSScreen) -> CGFloat {
            let shared = screen.frame.intersection(frame)
            return shared.width * shared.height
        }
        return NSScreen.screens.max { overlap($0) < overlap($1) }?.visibleFrame
    }

    @objc private func updateScreen() {
        guard let visibleFrame else { return }
        model.screen = ScreenMetrics(available: visibleFrame.size)
    }

    private func resize(to size: CGSize) {
        guard let visible = visibleFrame else { return }
        let origin = CGPoint(
            x: max(visible.minX, min(frame.minX, visible.maxX - size.width)),
            y: max(visible.minY, min(frame.maxY, visible.maxY) - size.height))
        setFrame(CGRect(origin: origin, size: size), display: true)
    }
}
