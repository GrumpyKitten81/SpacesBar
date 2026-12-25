# SpacesBar

A floating bar for macOS that shows a preview of every Space and switches to it on click.

![SpacesBar floating above the Dock with previews of six Spaces](docs/spacesbar.png)

*Illustration with fictional window contents, not a screenshot.*

- Previews of all Spaces, including those you have not visited yet
- Stays visible on every Space; the active one is outlined
- Click a preview to switch, drag the handle to move the bar, use the gear button for settings, right-click to quit
- Horizontal or vertical, with previews of any size or just numbers

## Requirements

- Apple silicon Mac with macOS 15 or later (tested on macOS 27.2 only)
- Xcode Command Line Tools (`xcode-select --install`)
- System Settings → Desktop & Dock → **Displays have separate Spaces** turned **off**; SpacesBar quits on launch otherwise
- The keyboard shortcuts `⌃←` and `⌃→` for switching Spaces enabled (macOS default)

## Install

```bash
git clone https://github.com/GrumpyKitten81/SpacesBar.git
cd SpacesBar
make
mkdir -p ~/Applications
ditto build/SpacesBar.app ~/Applications/SpacesBar.app
open ~/Applications/SpacesBar.app
```

On first launch SpacesBar asks for two permissions, one after the other:

| Permission | Used for |
| --- | --- |
| Screen Recording | Capturing the window previews; not needed when showing numbers only |
| Accessibility | Sending `⌃←` / `⌃→` to switch Spaces |

Previews are kept in memory only. SpacesBar neither stores them nor sends them anywhere.

## Settings

Click the gear button, or right-click the bar and choose **Einstellungen…**. Changes apply immediately.

| Setting | Values | Default |
| --- | --- | --- |
| Orientation (Ausrichtung) | Horizontal, vertical | Horizontal |
| Display (Anzeige) | Preview, number only | Preview |
| Preview size (Vorschaugröße) | 60 pt wide up to what fits on the screen | 150 pt |
| Start at login (Bei Anmeldung starten) | On, off | Off |

## Limitations

- Listing Spaces relies on private macOS interfaces, so a macOS update can break the app.
- Previews of inactive Spaces are refreshed about every 30 seconds.
- Some windows cannot be captured and are missing from the preview; most inactive Spaces show no wallpaper.
- The app's dialogs and menu are in German.

Updates, troubleshooting and technical details: [RUNBOOK.md](RUNBOOK.md)

## License

[MIT](LICENSE)
