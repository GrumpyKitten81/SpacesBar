import SwiftUI

struct DragHandle: View {
    let size: CGSize

    var body: some View {
        Image(systemName: "line.3.horizontal")
            .font(.title3.bold())
            .foregroundStyle(.secondary)
            .frame(width: size.width, height: size.height)
            .background(.quaternary, in: RoundedRectangle(cornerRadius: 8))
            .overlay(WindowDragArea())
            .help("Ziehen, um die Leiste zu verschieben")
    }
}

private struct WindowDragArea: NSViewRepresentable {
    func makeNSView(context: Context) -> WindowDragView { WindowDragView() }
    func updateNSView(_ view: WindowDragView, context: Context) {}
}

final class WindowDragView: NSView {
    override func acceptsFirstMouse(for event: NSEvent?) -> Bool { true }
    override func mouseDown(with event: NSEvent) { window!.performDrag(with: event) }
    override func resetCursorRects() { addCursorRect(bounds, cursor: .openHand) }
}
