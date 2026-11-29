# Plan: Modernize AppCloser for macOS 27

## Goal and context

Use the latest stable Apple toolchain and make AppCloser feel at home on the user's macOS 27
devices. The deployment minimum remains outside this work. The release focuses on a more visible
Liquid Glass treatment, exact normal quit requests, and working repository checks.

## Design philosophy

Keep the checklist familiar. Let macOS own standard chrome and use one custom glass action bar
where it improves the close workflow.

## Scope

- Modernize the SwiftUI window, toolbar, list, and bottom action area.
- Preserve normal macOS save prompts and identify selected running applications by instance.
- Refresh the editable icon source, bundled icon, README, agent guidance, and changelog.
- Remove the unused PyPI uploader that fails the source-file line limit.

## File scope

| File or directory | Intended change | Canonical source |
| --- | --- | --- |
| `Sources/` | SwiftUI window and graceful quit workflow | Swift source |
| `AppIcon.svg` and icon assets | Editable source and generated macOS icon bundle | SVG source |
| `README.md`, `AGENTS.md`, `docs/` | Onboarding, operational guidance, and release record | Repository evidence |

## Milestones

| M | Title | Summary | Goal |
| --- | --- | --- | --- |
| 1 | Glass workflow | Use the native toolbar and a single bottom glass action bar with accessible fallbacks. | The selection and close actions are clear, readable, and visibly native on macOS 27. |
| 2 | Exact quit requests | Track each selected running application, issue normal quit requests, and wait for completion. | The app leaves open when a selected application still needs attention. |
| 3 | Release hygiene | Refresh docs, icon assets, build scripts, and failing repository checks. | The package builds and the repository test suite passes. |

## Verification

- Run the Python 3.12 pytest suite.
- Build debug and release app bundles with the installed Swift toolchain.
- Inspect the icon at 16 and 1024 pixels.
- Check the glass action bar in light and dark appearances, Reduce Transparency, and Increase Contrast.
- Check that the original red and green row tints follow the quit and keep checkboxes.
- Use disposable apps and documents to verify save and cancel behavior for normal quit requests.

*Plan created with `vosslab-skills:medium-plan-drafter`.*
