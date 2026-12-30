#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENGINE="$ROOT/engine/rustudio"
SETTINGS="$ENGINE/crates/rustudio-core/src/rustudio_settings.rs"
ICONS="$ENGINE/crates/rustudio-addons/builtins/studio-icons/addon.toml"
RIBBON="$ENGINE/src/studio_ui.rs"
PANELS="$ENGINE/src/panels.rs"

for file in "$SETTINGS" "$ICONS" "$RIBBON" "$PANELS"; do
  if [[ ! -f "$file" ]]; then
    echo "Missing ruStudio source: $file" >&2
    echo "Run: git submodule update --init --recursive" >&2
    exit 1
  fi
done

python3 - "$SETTINGS" "$ICONS" "$RIBBON" "$PANELS" <<'PY'
from pathlib import Path
import re
import sys

settings, icons, ribbon, panels = map(Path, sys.argv[1:])

def set_string_constant(path: Path, name: str, value: str) -> None:
    text = path.read_text()
    pattern = rf'pub const {re.escape(name)}: &str = "[^"]*";'
    replacement = f'pub const {name}: &str = "{value}";'
    updated, count = re.subn(pattern, replacement, text, count=1)
    if count != 1:
        raise SystemExit(f"Could not safely locate {name} in {path}")
    if updated != text:
        path.write_text(updated)

set_string_constant(settings, "DEFAULT_UI_THEME", "rustudio.studio-dark")
set_string_constant(settings, "DEFAULT_ICON_PACK", "rustudio.studio-icons")

manifest = icons.read_text()
if 'id = "rustudio.studio-icons"' not in manifest:
    raise SystemExit("Expected built-in modern Studio icon pack was not found.")
old = 'platforms = ["desktop", "web"]'
new = 'platforms = ["desktop", "android", "web"]'
if old in manifest:
    icons.write_text(manifest.replace(old, new, 1))
elif new not in manifest:
    raise SystemExit("Could not safely enable the modern icon pack on Android.")

ribbon_text = ribbon.read_text()
for label in ['"Home"', '"Model"', '"Avatar"', '"UI"', '"Script"', '"Plugins"']:
    if label not in ribbon_text:
        raise SystemExit(f"Modern ribbon tab missing: {label}")

panel_text = panels.read_text()
required_layout = [
    'row("explorer", "Explorer", Right, &[Above("properties", 0.54)], 0.24)',
    'row("properties", "Properties", Right, &[Below("explorer", 0.46)], 0.24)',
    'row("output", "Output", Bottom, &[], 0.24)',
    'row("command_bar", "Command Bar", BottomFull, &[], 0.05)',
]
for row in required_layout:
    if row not in panel_text:
        raise SystemExit(f"Expected modern Studio dock placement missing: {row}")

print("ZensStudio UI preset applied:")
print("- Dark Studio theme")
print("- Modern Home / Model / Avatar / UI / Script / Plugins ribbon")
print("- Explorer above Properties on the right")
print("- Output at the bottom and Command Bar below the panes")
print("- Modern Studio icon pack enabled for Android")
PY
