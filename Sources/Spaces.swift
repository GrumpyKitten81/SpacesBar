import CoreGraphics

// DESIGN: macOS has no public API for listing Spaces; these SkyLight symbols are private and may change.
@_silgen_name("CGSMainConnectionID")
private func CGSMainConnectionID() -> Int32
@_silgen_name("CGSCopyManagedDisplaySpaces")
private func CGSCopyManagedDisplaySpaces(_ connection: Int32) -> CFArray
@_silgen_name("CGSCopyWindowsWithOptionsAndTags")
private func CGSCopyWindowsWithOptionsAndTags(
    _ connection: Int32, _ owner: UInt32, _ spaces: CFArray, _ options: UInt32,
    _ setTags: inout UInt64, _ clearTags: inout UInt64
) -> CFArray

struct Spaces: Equatable {
    let ids: [Int]
    let current: Int

    static func read() -> Spaces {
        let displays = CGSCopyManagedDisplaySpaces(CGSMainConnectionID()) as! [[String: Any]]
        precondition(displays.count == 1, "SpacesBar requires 'Displays have separate Spaces' to be off")
        let spaces = displays[0]["Spaces"] as! [[String: Any]]
        return Spaces(ids: spaces.map(id), current: id(displays[0]["Current Space"] as! [String: Any]))
    }

    static func windowsFrontToBack(in space: Int) -> [CGWindowID] {
        let excludingMinimized: UInt32 = 2
        var setTags: UInt64 = 0
        var clearTags: UInt64 = 0
        return CGSCopyWindowsWithOptionsAndTags(
            CGSMainConnectionID(), 0, [space] as CFArray, excludingMinimized, &setTags, &clearTags) as! [CGWindowID]
    }

    // DESIGN: switching sends the system shortcuts ctrl+left/right, which must stay enabled.
    func activate(_ target: Int) {
        let offset = ids.firstIndex(of: target)! - ids.firstIndex(of: current)!
        let arrowKey: CGKeyCode = offset > 0 ? 124 : 123
        for _ in 0..<abs(offset) {
            for keyDown in [true, false] {
                let event = CGEvent(keyboardEventSource: nil, virtualKey: arrowKey, keyDown: keyDown)!
                event.flags.insert(.maskControl)
                event.post(tap: .cghidEventTap)
            }
        }
    }

    private static func id(_ space: [String: Any]) -> Int { space["ManagedSpaceID"] as! Int }
}
