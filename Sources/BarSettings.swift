import Foundation

struct BarSettings: Equatable {
    var isVertical = false
    var showsPreviews = true
    var previewWidth = 150.0

    static func load() -> BarSettings {
        let initial = BarSettings()
        let defaults = UserDefaults.standard
        defaults.register(defaults: [
            "isVertical": initial.isVertical, "showsPreviews": initial.showsPreviews, "previewWidth": initial.previewWidth,
        ])
        return BarSettings(
            isVertical: defaults.bool(forKey: "isVertical"), showsPreviews: defaults.bool(forKey: "showsPreviews"),
            previewWidth: defaults.double(forKey: "previewWidth"))
    }

    func save() {
        UserDefaults.standard.set(isVertical, forKey: "isVertical")
        UserDefaults.standard.set(showsPreviews, forKey: "showsPreviews")
        UserDefaults.standard.set(previewWidth, forKey: "previewWidth")
    }
}
