import AppKit

let app = NSApplication.shared
app.setActivationPolicy(.accessory)
if let permission = Permission.firstMissing { try permission.requestAndRelaunch() }

let model = BarModel()
let panel = BarPanel(model: model)
panel.orderFrontRegardless()
model.start()
app.run()
