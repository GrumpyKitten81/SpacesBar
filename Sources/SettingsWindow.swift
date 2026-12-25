import SwiftUI

final class SettingsWindow: NSWindow {
    init(model: BarModel) {
        super.init(contentRect: .zero, styleMask: [.titled, .closable], backing: .buffered, defer: false)
        contentViewController = NSHostingController(rootView: SettingsView(model: model, loginItem: LoginItem()))
        title = "SpacesBar – Einstellungen"
        level = .floating
        collectionBehavior = .moveToActiveSpace
        isReleasedWhenClosed = false
        center()
    }

    func open() {
        NSApp.activate()
        makeKeyAndOrderFront(nil)
    }
}

struct SettingsView: View {
    @ObservedObject var model: BarModel
    @ObservedObject var loginItem: LoginItem

    var body: some View {
        Form {
            Picker("Ausrichtung", selection: $model.settings.isVertical) {
                Text("Horizontal").tag(false)
                Text("Vertikal").tag(true)
            }
            Picker("Anzeige", selection: $model.settings.showsPreviews) {
                Text("Vorschau").tag(true)
                Text("Nur Nummer").tag(false)
            }
            LabeledContent("Vorschaugröße") {
                Slider(value: previewWidth, in: BarLayout.minimumPreviewWidth...largestPreviewWidth)
                Text("\(Int(previewWidth.wrappedValue)) pt").monospacedDigit().frame(width: 50, alignment: .trailing)
            }
            .disabled(!model.settings.showsPreviews)
            Toggle("Bei Anmeldung starten", isOn: Binding { loginItem.isEnabled } set: { loginItem.setEnabled($0) })
        }
        .pickerStyle(.segmented)
        .formStyle(.grouped)
        .frame(width: 460)
        .fixedSize()
        .onChange(of: model.settings.showsPreviews) {
            DispatchQueue.main.async { Permission.firstMissing(for: model.settings)?.requestAndRelaunch() }
        }
    }

    private var largestPreviewWidth: CGFloat {
        max(model.layout.maximumPreviewWidth, BarLayout.minimumPreviewWidth + 1)
    }

    private var previewWidth: Binding<Double> {
        Binding { min(model.settings.previewWidth, largestPreviewWidth) } set: { model.settings.previewWidth = $0 }
    }
}
