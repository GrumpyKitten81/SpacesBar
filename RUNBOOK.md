# Runbook

## Architecture

| File | Responsibility |
| --- | --- |
| `main.swift` | Permission check and startup |
| `Permission.swift` | Requests missing permissions one at a time, relaunching after each |
| `Spaces.swift` | Lists Spaces and their windows, switches Spaces |
| `DesktopCapture.swift` | Composes a Space preview from single window captures |
| `BarModel.swift` | State and refresh schedule |
| `BarSettings.swift` | Stored settings |
| `BarLayout.swift` | All sizes, derived from settings, number of Spaces and screen |
| `BarPanel.swift` | Floating window on all Spaces, kept within the screen |
| `BarView.swift`, `DragHandle.swift`, `SettingsWindow.swift` | User interface |

### Listing Spaces

macOS has no public API for this. `Spaces.swift` uses three private SkyLight functions: `CGSMainConnectionID`, `CGSCopyManagedDisplaySpaces` and `CGSCopyWindowsWithOptionsAndTags`. After a macOS update, check these first.

### Previews

ScreenCaptureKit captures only the visible Space as a whole. Each preview is therefore drawn from individual window captures in stacking order. If capturing a window fails, its last image is kept.

| Space | Refresh |
| --- | --- |
| Active | Every 2 seconds |
| Inactive | About every 30 seconds |

While macOS animates a Space switch, it reports all windows shifted sideways, including the bar. A refresh that finds the bar shifted is skipped, so previews never show a half-finished switch.

On a setup with 2 displays and 6 Spaces this costs roughly 20 % of one CPU core, including WindowServer and `replayd`. Refreshing every Space on each cycle cost about 35 %. The intervals are set in `BarModel.swift`. With numbers only, nothing is captured.

### Switching

SpacesBar sends `⌃←` or `⌃→` once per Space between the active one and the target.

## Update

The app is signed ad hoc, so macOS ties the permissions to one specific build. Every rebuild that changes the binary requires granting both again.

```bash
git pull
make
pkill -x SpacesBar
ditto build/SpacesBar.app ~/Applications/SpacesBar.app
tccutil reset ScreenCapture local.spacesbar
tccutil reset Accessibility local.spacesbar
open ~/Applications/SpacesBar.app
```

## Autostart

Enable, with the app installed in `~/Applications`:

```bash
mkdir -p ~/Library/LaunchAgents
cat > ~/Library/LaunchAgents/local.spacesbar.plist <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0">
<dict>
    <key>Label</key><string>local.spacesbar</string>
    <key>ProgramArguments</key><array><string>$HOME/Applications/SpacesBar.app/Contents/MacOS/SpacesBar</string></array>
    <key>AssociatedBundleIdentifiers</key><string>local.spacesbar</string>
    <key>LimitLoadToSessionType</key><string>Aqua</string>
    <key>ProcessType</key><string>Interactive</string>
    <key>RunAtLoad</key><true/>
</dict>
</plist>
PLIST
pkill -x SpacesBar
launchctl bootstrap gui/$(id -u) ~/Library/LaunchAgents/local.spacesbar.plist
```

Disable:

```bash
launchctl bootout gui/$(id -u)/local.spacesbar
rm ~/Library/LaunchAgents/local.spacesbar.plist
```

## Settings

Stored in the `local.spacesbar` user defaults as `isVertical`, `showsPreviews` and `previewWidth`. If the previews do not fit on the screen, they are shown smaller without changing the stored size.

Reset settings and bar position, with SpacesBar closed:

```bash
defaults delete local.spacesbar
```

## Troubleshooting

| Symptom | Cause and fix |
| --- | --- |
| Permission dialog keeps returning although the switch is on | The grant belongs to an older build. Run both `tccutil reset` commands from [Update](#update) and grant again. |
| Click does not switch Spaces | Enable `⌃←` / `⌃→` under System Settings → Keyboard → Keyboard Shortcuts → Mission Control. |
| App quits right after launch | Turn off "Displays have separate Spaces", then log out and back in. |
| A window is missing from its preview | ScreenCaptureKit cannot capture it, usually logged with code `-3811`. |

Capture errors:

```bash
log show --last 5m --predicate 'subsystem == "local.spacesbar"'
```

## Uninstall

Disable autostart if enabled, then:

```bash
pkill -x SpacesBar
rm -r ~/Applications/SpacesBar.app
defaults delete local.spacesbar
tccutil reset ScreenCapture local.spacesbar
tccutil reset Accessibility local.spacesbar
```
