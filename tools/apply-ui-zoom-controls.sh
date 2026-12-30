#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
RIBBON="$ROOT/engine/rustudio/src/studio_ribbon.rs"
STUDIO_UI="$ROOT/engine/rustudio/src/studio_ui.rs"

for file in "$RIBBON" "$STUDIO_UI"; do
  if [[ ! -f "$file" ]]; then
    echo "Missing ruStudio source: $file" >&2
    echo "Run: git submodule update --init --recursive" >&2
    exit 1
  fi
done

python3 - "$RIBBON" "$STUDIO_UI" <<'PY'
from pathlib import Path
import sys

ribbon_path, ui_path = map(Path, sys.argv[1:])
ribbon = ribbon_path.read_text()
ui = ui_path.read_text()

# Remove the earlier, misplaced always-visible top-row controls if the old
# patch was already applied. Zoom stays in the Roblox-style View menu.
call = "            self.ui_zoom_controls(ui);\n"
method_start = "    /// Always-visible editor UI scale controls (separate from viewport camera zoom).\n"
method_end = "    fn mobile_ui_toggle_button(&mut self, ui: &mut egui::Ui) {"

if call in ribbon:
    ribbon = ribbon.replace(call, "", 1)
if method_start in ribbon:
    start = ribbon.index(method_start)
    end = ribbon.find(method_end, start)
    if end < 0:
        raise SystemExit("Could not safely locate the end of the old UI zoom method.")
    ribbon = ribbon[:start] + ribbon[end:]
ribbon_path.write_text(ribbon)

view_start = ui.find("pub const VIEW:")
if view_start < 0:
    raise SystemExit("Could not find ruStudio's View menu definition.")
view_end = ui.find("\npub const ", view_start + 1)
view_block = ui[view_start:view_end if view_end >= 0 else len(ui)]
required = [
    'I("Zoom In", "Ctrl+=", "zoom_in")',
    'I("Zoom Out", "Ctrl+-", "zoom_out")',
    'I("Reset Zoom", "Ctrl+0", "zoom_reset")',
]
missing = [entry for entry in required if entry not in view_block]
if missing:
    raise SystemExit("Missing required View menu zoom actions: " + ", ".join(missing))

print("Verified UI Zoom In / Zoom Out / Reset Zoom in the View menu.")
print("No zoom controls are added beside Play, account, or the top-row controls.")
PY
