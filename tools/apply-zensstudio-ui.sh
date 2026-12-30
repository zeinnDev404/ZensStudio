#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENGINE="$ROOT/engine/rustudio"
SETTINGS="$ENGINE/crates/rustudio-core/src/rustudio_settings.rs"
ICONS="$ENGINE/crates/rustudio-addons/builtins/studio-icons/addon.toml"
ICON_SPEC="$ENGINE/crates/rustudio-addons/builtins/studio-icons/icons/studio-icons.toml"
RIBBON="$ENGINE/src/studio_ui.rs"
RIBBON_CONTENT="$ENGINE/src/studio_ribbon.rs"
RIBBON_ICONS="$ENGINE/src/addons/studio_icons.rs"
PANELS="$ENGINE/src/panels.rs"

for file in "$SETTINGS" "$ICONS" "$ICON_SPEC" "$RIBBON" "$RIBBON_CONTENT" "$RIBBON_ICONS" "$PANELS"; do
  if [[ ! -f "$file" ]]; then
    echo "Missing ruStudio source: $file" >&2
    echo "Run: git submodule update --init --recursive" >&2
    exit 1
  fi
done

python3 - "$SETTINGS" "$ICONS" "$ICON_SPEC" "$RIBBON" "$RIBBON_CONTENT" "$RIBBON_ICONS" "$PANELS" <<'PY'
from pathlib import Path
import re
import sys

settings, manifest_path, icon_spec_path, ribbon_state_path, ribbon_path, icon_loader_path, panels_path = map(Path, sys.argv[1:])
settings_text = settings.read_text()
manifest = manifest_path.read_text()
icon_spec = icon_spec_path.read_text()
ribbon_state = ribbon_state_path.read_text()
ribbon = ribbon_path.read_text()
icon_loader = icon_loader_path.read_text()
panels = panels_path.read_text()

def set_string_constant(source: str, name: str, value: str) -> str:
    pattern = rf'pub const {re.escape(name)}: &str = "[^"]*";'
    updated, count = re.subn(pattern, f'pub const {name}: &str = "{value}";', source, count=1)
    if count != 1:
        raise SystemExit(f"Could not safely locate {name} in {settings}")
    return updated

settings_text = set_string_constant(settings_text, "DEFAULT_UI_THEME", "rustudio.studio-dark")
settings_text = set_string_constant(settings_text, "DEFAULT_ICON_PACK", "rustudio.studio-icons")
settings.write_text(settings_text)

if 'id = "rustudio.studio-icons"' not in manifest:
    raise SystemExit("Expected built-in Roblox Studio icon pack was not found.")
if 'studio_source = "modern"' not in icon_spec:
    raise SystemExit("Icon pack is not configured to use Modern Studio textures.")
manifest = re.sub(
    r'^platforms\s*=\s*\[[^\]]*\]',
    'platforms = ["desktop", "android", "web"]',
    manifest,
    count=1,
    flags=re.MULTILINE,
)
if 'platforms = ["desktop", "android", "web"]' not in manifest:
    raise SystemExit("Could not safely enable the modern icon pack on Android.")
manifest_path.write_text(manifest)

# A few ruStudio-only ribbon actions do not have a dedicated Roblox texture.
# Reuse the closest existing Modern Studio texture rather than showing a
# legacy/classic sprite or a non-Studio glyph for those controls.
modern_aliases = {
    '"constraint_details" => "RibbonHingeConstraint",',
    '"show_welds" | "draw_constraints_on_top" => "RibbonWeldConstraint",',
    '"material_generator" | "generate_texture" => "RibbonMaterial",',
    '"generate_mesh" => "RibbonPart",',
    '"bee_animate" => "RibbonAnimation",',
    '"nine_slice_editor" => "RibbonFrame",',
    '"path_editor" => "RibbonGUI",',
    '"texture_viewer" => "RibbonMeshTextureTool",',
    '"panel_bytecode" => "RibbonScript",',
}
for alias in modern_aliases:
    if alias not in icon_loader:
        marker = '        _ => return None,'
        if marker not in icon_loader:
            raise SystemExit("Could not safely extend the Modern Studio ribbon icon map.")
        icon_loader = icon_loader.replace(marker, f"        {alias}" + "\n" + marker, 1)
icon_loader_path.write_text(icon_loader)

required_tabs = ['Home', 'Model', 'Avatar', 'Ui', 'Script', 'Plugins']
for tab in required_tabs:
    if f'RibbonTab::{tab}' not in ribbon_state or f'RibbonTab::{tab}' not in ribbon:
        raise SystemExit(f"Expected modern ribbon tab is missing: {tab}")

required_actions = [
    "tool_select", "tool_move", "tool_scale", "tool_rotate", "transform",
    "terrain_editor", "character", "gui", "script", "import_model", "anchor",
    "panel_explorer", "panel_properties", "toolbox", "asset_manager",
    "experience_settings", "pivot", "pivot_reset", "weld", "constraint_details",
    "show_welds", "draw_constraints_on_top", "material_generator", "generate_mesh",
    "generate_texture", "texture_tool", "align", "union", "intersect", "negate",
    "separate", "avatar_settings", "avatar_setup", "bee_animate", "graph_editor",
    "ui_frame", "ui_label", "ui_input", "style_editor", "nine_slice_editor",
    "path_editor", "texture_viewer", "script_back", "script_fwd", "format_document",
    "find_in_place", "goto_line", "command_bar", "panel_output", "breakpoints",
    "call_stack", "watch", "script_analysis", "script_activity", "panel_bytecode",
    "attachment", "constraint",
]
for action in required_actions:
    if f'"{action}"' not in ribbon:
        raise SystemExit(f"Expected ribbon action is missing: {action}")

if "paint_studio_ribbon_icon" not in ribbon or "resolve_modern_ribbon_icon" not in icon_loader:
    raise SystemExit("Modern Studio ribbon icon resolver is not connected to the ribbon.")

required_layout = [
    'row("explorer", "Explorer", Right, &[Above("properties", 0.54)], 0.24)',
    'row("properties", "Properties", Right, &[Below("explorer", 0.46)], 0.24)',
    'row("output", "Output", Bottom, &[], 0.24)',
    'row("command_bar", "Command Bar", BottomFull, &[], 0.05)',
]
for row in required_layout:
    if row not in panels:
        raise SystemExit(f"Expected modern Studio dock placement missing: {row}")

map_match = re.search(r'fn ribbon_stem_for_action\(action: &str\).*?\n}', icon_loader, re.S)
if not map_match:
    raise SystemExit("Could not inspect the Modern Studio ribbon icon action map.")
mapped = set()
for aliases in re.findall(r'"([^"]+)"\s*=>', map_match.group(0)):
    mapped.update(part.strip() for part in aliases.split("|"))
fallback = [action for action in required_actions if action not in mapped]

print("ZensStudio modern UI preset applied and source-checked:")
print("- Dark Studio theme selected.")
print("- Home / Model / Avatar / UI / Script / Plugins ribbon and required action IDs verified.")
print("- Explorer above Properties on the right; Output and Command Bar at the bottom.")
print("- Modern Roblox Studio icon pack selected and enabled for Android.")
print(f"- Modern ribbon texture mappings: {len(required_actions) - len(fallback)}/{len(required_actions)}.")
if fallback:
    print("- These actions retain ruStudio's fallback glyph until a matching Studio texture is available: " + ", ".join(fallback))
print("- Actual modern PNG textures still require compatible Studio content files at runtime.")
PY

# Apply the always-visible editor UI zoom controls as part of the ZensStudio preset.
bash "$ROOT/tools/apply-ui-zoom-controls.sh"
