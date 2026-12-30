# ZensStudio — modern Roblox Studio UI inventory

ZensStudio uses the ruStudio editor implementation at the pinned upstream revision, not a recreated screenshot or a legacy 2013 layout. The preset is applied by `tools/apply-zensstudio-ui.sh`.

## Current upstream UI source

| Area | Source | What it provides |
|---|---|---|
| Ribbon tabs and window chrome | `src/studio_ui.rs` | Home, Model, Avatar, UI, Script and Plugins tabs; top controls and menu state |
| Ribbon contents and controls | `src/studio_ribbon.rs` | Contextual toolbar groups, dropdowns, action dispatch, touch scrolling and compact ribbon |
| Action behavior and availability | `src/studio_actions.rs` | Actual handlers and contextual enabled/disabled state; unsupported actions are disabled rather than simulated |
| Dock layout and resizing | `src/panels.rs` | Viewport, Explorer, Properties, Output, Command Bar and other dockable panels |
| Explorer and insert-object metadata | `src/studio_panels.rs` | Class ordering, object insertion and Explorer metadata |
| Modern icon loader | `src/addons/studio_icons.rs` | Reads Modern Studio ribbon/class textures from compatible local Studio content |
| Theme and icon defaults | `crates/rustudio-core/src/rustudio_settings.rs` | Default dark Studio theme and icon-pack selection |
| Built-in icon pack | `crates/rustudio-addons/builtins/studio-icons/` | Declares the Modern Roblox Studio icon source |

## Ribbon contents

- **Home:** Select, Move, Scale, Rotate, Transform, Part, Terrain, Character, GUI, Script, Import, Material, Color, Group, Lock, Anchor, Explorer, Properties, Toolbox, Assets and Experience Settings.
- **Model:** Transform and pivot tools, Part, Effect, Attachment, Constraint, Weld, constraint display controls, Material/Color, optional generation tools, Texture, Group/Lock, Align and Boolean operations (Union, Intersect, Negate, Separate).
- **Avatar:** Avatar Settings, Character, Setup, Accessory, Layered, UGC Validation, Clip Editor+ and Graph Editor.
- **UI:** GUI, Frame, Label, Input, Appearance, Layout, Constraint, Style Editor, 9-Slice, Path2D and Textures.
- **Script:** Back/Forward, Script, Format, Find, Go to Line, Command Bar, Output, Breakpoints, Call Stack, Watch, Analysis, Script Activity and Bytecode.
- **Plugins:** Toolbars supplied by loaded plugins/addons.

Buttons use ruStudio's existing action dispatcher. Their enabled state depends on selection, edit/play state, installed plugins and available engine capabilities. A visible but unavailable operation is disabled; it is not represented as a working feature.

## Layout

- Central live 3D viewport and script tabs.
- Explorer above Properties in the right dock.
- Output in the bottom dock.
- Command Bar in a narrow bottom strip.
- Existing dock separators and panel movement/resizing remain in use.
- Small touch displays use ruStudio's compact ribbon behavior.

## Modern icon behavior and Android limitation

The selected icon pack is `rustudio.studio-icons`, whose icon specification is `studio_source = "modern"`. The preset enables the pack for Android as well as desktop and web. The resolver reads files such as `content/studio_svg_textures/Shared/Ribbon/Dark/Medium/...` from the local Studio content directory; it does not bundle proprietary Roblox Studio texture files.

Therefore, selecting the modern pack does **not** by itself guarantee that every modern image is present on Android. If the compatible content files are unavailable, ruStudio uses its bundled fallback glyph for that icon. The apply script also maps the remaining 11 ruStudio-only ribbon actions to the closest existing Modern Studio ribbon textures (for example, weld-display controls reuse the weld texture and Bytecode reuses the Script texture). This avoids Tabler/classic glyphs for those ribbon controls, but those aliases are visual approximations rather than dedicated Roblox toolbar assets. If the compatible content files are unavailable, the renderer still falls back. No legacy/classic icon pack is selected.

## Apply and verify

From the ZensStudio repository root:

```sh
git submodule update --init --recursive
bash tools/apply-zensstudio-ui.sh
```

The script checks the six ribbon tabs, required toolbar action IDs, modern icon resolver connection and dock placements. It changes the checked-out submodule working tree; the parent repository stores the preset script and pinned submodule reference, not a second copy of the upstream Rust source. Android build and visual runtime verification are still required before claiming the UI is complete on-device.
