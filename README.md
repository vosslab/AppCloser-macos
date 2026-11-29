# AppCloser

A native macOS utility for choosing open apps to quit before signing out, with ordinary apps selected by default and menu bar apps available on request.

<!-- screenshots:begin (managed by screenshot-docs) -->
<!-- screenshots:end -->

## Why use it

AppCloser provides a focused way to clear a busy desktop while keeping macOS in control of each
app's normal quit behavior.

- Lists open user-facing apps with their icons.
- Keeps menu bar and accessory apps out of the initial checklist.
- Lets you select, clear, refresh, and confirm a group of quit requests.
- Preserves each app's normal save prompt for unsaved documents.
- Uses native macOS controls, including the current system glass appearance.

## Quick start

Build a release app bundle with Swift 6.4 or later and the macOS 27 SDK.

```bash
./build_release.sh
open AppCloser.app
```

The script creates `AppCloser.app` at the repository root. Open it, leave the apps you want to
close selected, and choose **Quit Selected Apps**. macOS presents each selected app's usual save
prompt when needed.

## Use it

Regular apps begin selected. Red rows are marked to quit and green rows stay open. Turn on
**Include menu bar apps** when you also want to review apps that normally run without a Dock icon.
Use the toolbar to refresh the list or adjust the whole selection before sending quit requests.

AppCloser sends normal quit requests and exits after those apps have closed. If an app stays open,
such as after canceling its save prompt, AppCloser stays available so you can return to the list.

To quit your browser and editor while a playlist keeps playing, deselect your music app before
confirming. If the editor has unsaved changes, decide whether to save them in the editor's prompt.

## Development

The project is a Swift Package Manager executable. Run a debug build with:

```bash
./build_debug.sh
```

Run the repository checks with:

```bash
source source_me.sh && /opt/homebrew/opt/python@3.12/bin/python3.12 -m pytest tests/
```

[AppIcon.svg](AppIcon.svg) is the editable app icon. After editing it, run
`./devel/generate_app_icon.sh` with ImageMagick installed to regenerate the bundled icon.

## Project notes

- [docs/SWIFT_STYLE.md](docs/SWIFT_STYLE.md) describes the macOS and Swift conventions.
- [docs/LIQUID_GLASS.md](docs/LIQUID_GLASS.md) explains the visual-system guidance.
- [docs/PYTEST_STYLE.md](docs/PYTEST_STYLE.md) describes the repository test policy.
- [docs/CHANGELOG.md](docs/CHANGELOG.md) records changes.
- [LICENSE](LICENSE) contains the GNU Lesser General Public License version 2.1.
