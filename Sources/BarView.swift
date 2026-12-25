import SwiftUI

struct BarView: View {
    @ObservedObject var model: BarModel
    let openSettings: () -> Void

    var body: some View {
        stack(vertically: model.layout.isVertical, spacing: BarLayout.spacing) {
            controls
            ForEach(Array(model.spaces.ids.enumerated()), id: \.element) { index, id in
                Button { model.activate(id) } label: { tile(id, number: index + 1) }.buttonStyle(.plain)
            }
        }
        .fixedSize()
        .padding(BarLayout.padding)
        .background(.ultraThinMaterial, in: RoundedRectangle(cornerRadius: 16))
        .contextMenu {
            Button("Einstellungen…", action: openSettings)
            Button("SpacesBar beenden") { NSApp.terminate(nil) }
        }
    }

    private var controls: some View {
        stack(vertically: model.layout.areControlsStackedVertically, spacing: BarLayout.controlSpacing) {
            DragHandle(size: model.layout.handle)
            Button(action: openSettings) {
                Image(systemName: "gearshape.fill")
                    .foregroundStyle(.secondary)
                    .frame(width: model.layout.settingsButton.width, height: model.layout.settingsButton.height)
                    .background(.quaternary, in: RoundedRectangle(cornerRadius: 8))
                    .contentShape(Rectangle())
            }
            .buttonStyle(.plain)
            .help("Einstellungen")
        }
    }

    private func stack(vertically: Bool, spacing: CGFloat, @ViewBuilder content: () -> some View) -> some View {
        let layout = vertically ? AnyLayout(VStackLayout(spacing: spacing)) : AnyLayout(HStackLayout(spacing: spacing))
        return layout { content() }
    }

    private func tile(_ id: Int, number: Int) -> some View {
        let shape = RoundedRectangle(cornerRadius: 8)
        return ZStack(alignment: .bottomLeading) {
            shape.fill(.quaternary)
            if model.settings.showsPreviews { preview(id, number: number) } else { numberLabel(number) }
        }
        .frame(width: model.layout.tile.width, height: model.layout.tile.height)
        .clipShape(shape)
        .overlay(shape.strokeBorder(id == model.spaces.current ? Color.accentColor : .clear, lineWidth: 3))
        .contentShape(shape)
    }

    @ViewBuilder
    private func preview(_ id: Int, number: Int) -> some View {
        if let image = model.previews[id] { Image(decorative: image, scale: 2).resizable() }
        Text("\(number)").font(.caption.bold()).padding(.horizontal, 6).padding(.vertical, 2)
            .background(.regularMaterial, in: Capsule()).padding(5)
    }

    private func numberLabel(_ number: Int) -> some View {
        Text("\(number)").font(.title3.bold()).frame(maxWidth: .infinity, maxHeight: .infinity)
    }
}
