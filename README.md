# ZensStudio

ZensStudio is an Android-focused Roblox development environment built on the **ruStudio** codebase.

## Engine

The engine source is included as a Git submodule:

- Upstream: https://github.com/rustudio-org/rustudio
- Local path: `engine/rustudio`
- Upstream branch tracked at the pinned commit recorded by the submodule.

ZensStudio will adapt the existing ruStudio Android editor and engine rather than recreate its core systems from scratch. The intended work is to rebrand and adapt the interface for the ZensStudio identity while preserving the engine's functional editor, Luau runtime, rendering, physics, project handling, and Android support.

## Modern Roblox Studio icons

ZensStudio uses ruStudio's built-in modern Roblox Studio icon pack as its target default, including class icons for Explorer/Insert Object, ribbon icons, and Script Editor autocomplete icons. Apply the Android/default-pack integration before building:

```sh
git submodule update --init --recursive
bash tools/enable-modern-studio-icons.sh
```

See [docs/ICON_INTEGRATION.md](docs/ICON_INTEGRATION.md) for asset availability, fallback behavior, and licensing details. Proprietary Roblox Studio icon files are not bundled or redistributed by this repository; ruStudio loads them from locally available Studio content and falls back when unavailable.

## License and attribution

ruStudio is licensed under **GNU GPL-3.0-only**. ZensStudio's combined/derivative distribution must comply with GPL-3.0, retain upstream copyright and license notices, and clearly identify modifications. See the upstream repository and license:

https://github.com/rustudio-org/rustudio

## Development

Active integration branch: `development`.

Do not treat the UI as a mockup: changes should connect to the actual ruStudio editor and runtime systems and be validated on Android.
