#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
RIBBON="$ROOT/engine/rustudio/src/studio_ribbon.rs"

if [[ ! -f "$RIBBON" ]]; then
  echo "Missing ruStudio source: $RIBBON" >&2
  echo "Run: git submodule update --init --recursive" >&2
  exit 1
fi

python3 - "$RIBBON" <<'PY'
from pathlib import Path
import sys

path = Path(sys.argv[1])
source = path.read_text()

call_anchor = "            left_end = ui.cursor().min.x;"
method_anchor = "    fn mobile_ui_toggle_button(&mut self, ui: &mut egui::Ui) {"
call = "            self.ui_zoom_controls(ui);\n"
method = '''    /// Always-visible editor UI scale controls (separate from viewport camera zoom).
    fn ui_zoom_controls(&mut self, ui: &mut egui::Ui) {
        ui.separator();

        let out = ui
            .add_sized([25.0, 23.0], egui::Button::new("−"))
            .on_hover_text("Zoom UI out (Ctrl+-)");
        self.ui_rects.insert("ui.zoom_out", out.rect);
        if out.clicked() {
            self.ui_action(ui.ctx(), "zoom_out");
        }

        let scale = ui
            .add_sized(
                [42.0, 23.0],
                egui::Button::new(format!("{:.0}%", self.ui.zoom * 100.0)),
            )
            .on_hover_text("Current editor UI scale — click to reset to 100% (Ctrl+0)");
        self.ui_rects.insert("ui.zoom_reset", scale.rect);
        if scale.clicked() {
            self.ui_action(ui.ctx(), "zoom_reset");
        }

        let inc = ui
            .add_sized([25.0, 23.0], egui::Button::new("+"))
            .on_hover_text("Zoom UI in (Ctrl+=)");
        self.ui_rects.insert("ui.zoom_in", inc.rect);
        if inc.clicked() {
            self.ui_action(ui.ctx(), "zoom_in");
        }
    }

'''
if call in source and method in source:
    print("UI zoom controls already applied; no changes made.")
    raise SystemExit(0)
if source.count(call_anchor) != 1:
    raise SystemExit(f"Expected exactly one top-row insertion point, found {source.count(call_anchor)}.")
if source.count(method_anchor) != 1:
    raise SystemExit(f"Expected exactly one method insertion point, found {source.count(method_anchor)}.")

source = source.replace(call_anchor, call + call_anchor, 1)
source = source.replace(method_anchor, method + method_anchor, 1)
path.write_text(source)
print("Added persistent UI zoom controls: −, current scale/reset, +.")
PY
