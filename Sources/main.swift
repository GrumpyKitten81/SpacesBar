import AppKit

let app = NSApplication.shared
app.setActivationPolicy(.accessory)
let settings = BarSettings.load()
Permission.firstMissing(for: settings)?.requestAndRelaunch()

let model = BarModel(settings: settings, screen: ScreenMetrics(available: NSScreen.main!.visibleFrame.size))
let settingsWindow = SettingsWindow(model: model)
let panel = BarPanel(model: model, openSettings: settingsWindow.open)
panel.orderFrontRegardless()
model.start(bar: panel)
app.run()
