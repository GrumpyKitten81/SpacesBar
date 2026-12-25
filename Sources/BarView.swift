import SwiftUI

struct BarView: View {
    @ObservedObject var model: BarModel
    let aspectRatio: CGFloat

    var body: some View {
        HStack(spacing: 8) {
            DragHandle()
            ForEach(Array(model.spaces.ids.enumerated()), id: \.element) { index, id in
                Button { model.activate(id) } label: { thumbnail(id, number: index + 1) }.buttonStyle(.plain)
            }
        }
        .fixedSize()
        .padding(10)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
        .contextMenu { Button("SpacesBar beenden") { NSApp.terminate(nil) } }
    }

    private func thumbnail(_ id: Int, number: Int) -> some View {
        let shape = RoundedRectangle(cornerRadius: 8)
        let isCurrent = id == model.spaces.current
        return ZStack(alignment: .bottomLeading) {
            shape.fill(.quaternary)
            if let preview = model.previews[id] { Image(decorative: preview, scale: 2).resizable() }
            Text("\(number)").font(.caption.bold()).padding(.horizontal, 6).padding(.vertical, 2)
                .background(.regularMaterial, in: Capsule()).padding(5)
        }
        .frame(width: BarModel.thumbnailWidth, height: BarModel.thumbnailWidth / aspectRatio)
        .clipShape(shape)
        .overlay(shape.strokeBorder(isCurrent ? Color.accentColor : .clear, lineWidth: 3))
        .contentShape(shape)
    }
}
