import SwiftUI

final class BarPanel: NSPanel {
    init(model: BarModel) {
        super.init(contentRect: .zero, styleMask: [.borderless, .nonactivatingPanel], backing: .buffered, defer: false)
        let desktop = NSScreen.screens.map(\.frame).reduce(CGRect.null) { $0.union($1) }
        let host = NSHostingController(rootView: BarView(model: model, aspectRatio: desktop.width / desktop.height))
        host.sizingOptions = .preferredContentSize
        contentViewController = host
        level = .floating
        collectionBehavior = [.canJoinAllSpaces, .stationary, .fullScreenAuxiliary]
        hidesOnDeactivate = false
        backgroundColor = .clear
        isOpaque = false
        setContentSize(host.view.fittingSize)
        center()
        setFrameAutosaveName("SpacesBar")
    }
}
