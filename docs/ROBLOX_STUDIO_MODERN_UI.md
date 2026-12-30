# ZensStudio — modern Roblox Studio UI preset

This preset configures the actual ruStudio editor UI used by ZensStudio. It is not a standalone mockup.

## Reference and structure

The layout follows Roblox Creator Hub's current Studio interface documentation and the newer Flexible Studio UI:

- Top mezzanine: playtest controls, ribbon tabs, collaboration/account area.
- Ribbon tabs: Home, Model, Avatar, UI, Script, Plugins; toolbar contents change with the selected tab.
- Center: the live 3D viewport and script document tabs.
- Right dock: Explorer above Properties.
- Bottom dock: Output and related diagnostics.
- Bottom full-width strip: Command Bar.
- Dock panels remain movable/resizable through ruStudio's existing dock system.

Official references:
- https://create.roblox.com/docs/studio/overview
- https://create.roblox.com/docs/tutorials/curriculums/studio/explore-ui
- https://devforum.roblox.com/t/an-update-on-the-new-flexible-studio-ui/4085392

## Dark appearance and mobile density

The preset selects the built-in dark Studio theme as the default. ruStudio's existing compact-layout logic selects compact density on small touch displays and preserves the wider desktop ribbon on larger displays. Android remains touch-oriented while retaining the same panel hierarchy.

## Apply before building

From the repository root:

    git submodule update --init --recursive
    bash tools/apply-zensstudio-ui.sh

The script makes deterministic edits inside the checked-out submodule and validates the expected ribbon tabs and dock placements. As with the icon preset, these submodule edits are local to the checkout and are not themselves committed as engine source in the parent repository. A maintained ruStudio fork is required to make them permanent in the engine's own Git history.

## Source inventory

See [MODERN_UI_SOURCE_INVENTORY.md](MODERN_UI_SOURCE_INVENTORY.md) for the exact upstream files used for the ribbon, actions, dock layout, Explorer metadata, themes and modern icon resolver, plus the contents of each ribbon tab.

## Scope and verification

This configures the upstream editor's existing real ribbon, dock, Explorer, Properties, Output, and Command Bar systems. It does not replace them with screenshots or placeholder controls. It has not yet been built or visually tested on Android; no APK is claimed by this change.
