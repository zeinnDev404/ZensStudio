# ZensStudio

ZensStudio is an Android-focused Roblox development environment built on the **ruStudio** codebase.

## Engine

The engine source is included as a Git submodule:

- Upstream: https://github.com/rustudio-org/rustudio
- Local path: engine/rustudio
- Upstream branch tracked at the pinned commit recorded by the submodule.

ZensStudio adapts the existing ruStudio Android editor and engine rather than recreating its core systems from scratch.

## Modern Roblox Studio UI

ZensStudio targets Roblox Studio's newer Flexible Studio UI structure in dark mode: a top mezzanine and contextual ribbon, central live viewport, Explorer above Properties on the right, and Output / Command Bar along the bottom. The existing ruStudio dock and editor systems are used rather than static UI mockups.

Apply the UI preset before building:

    git submodule update --init --recursive
    bash tools/apply-zensstudio-ui.sh

See docs/ROBLOX_STUDIO_MODERN_UI.md for the layout reference and docs/MODERN_UI_SOURCE_INVENTORY.md for the exact upstream source files, ribbon contents, action coverage, and Android icon limitations.

## Modern Roblox Studio icons

The built-in modern icon pack is selected as the target default, including Explorer/class icons, ribbon icons, and Script Editor autocomplete icons. The UI preset above also enables the pack on Android. See docs/ICON_INTEGRATION.md for asset availability, fallback behavior, and licensing details.

Proprietary Roblox Studio icon files are not bundled or redistributed by this repository; ruStudio loads compatible content when available and falls back when unavailable.

## License and attribution

ruStudio is licensed under **GNU GPL-3.0-only**. ZensStudio's combined/derivative distribution must comply with GPL-3.0, retain upstream copyright and license notices, and clearly identify modifications. See https://github.com/rustudio-org/rustudio.

## Development

Active integration branch: development. Do not treat a successful configuration step as an Android build; validate the actual APK on device before claiming runtime completion.
