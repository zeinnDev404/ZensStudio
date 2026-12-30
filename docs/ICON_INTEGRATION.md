# Modern Roblox Studio icons

ZensStudio selects ruStudio's built-in **Roblox Studio (Modern)** icon pack by default.

## What this integration changes

- Sets the default icon pack to `rustudio.studio-icons`.
- Enables that built-in pack on Android as well as desktop and web.
- Uses ruStudio's existing modern class-icon, ribbon-icon, and autocomplete-icon resolvers.
- Keeps ruStudio's fallback icon set when a matching modern asset is unavailable.

## Asset availability and licensing

The upstream resolver reads icon files from the local Roblox Studio content directory, including the `content/studio_svg_textures/Shared` tree. The upstream project does not bundle those proprietary icon files. ZensStudio therefore does not copy or redistribute Roblox Studio icon assets in this repository. Modern icons appear when compatible Studio content is available locally; otherwise the editor falls back cleanly.

## Apply before building

Initialize the pinned engine submodule, then run:

```sh
git submodule update --init --recursive
bash tools/enable-modern-studio-icons.sh
```

The script makes a small, deterministic source adjustment inside the checked-out submodule. Because the submodule is pinned, these local changes are not stored in the parent repository's Git history. To make them permanent in the engine source, carry the same changes in a maintained ruStudio fork and update the submodule pointer to that fork commit.

This integration has not yet been built or visually tested on Android.
