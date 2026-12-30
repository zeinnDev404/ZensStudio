#!/usr/bin/env python3
"""Audit ruStudio menu entries against the action-state and action-dispatch code.

Run after:
  git submodule update --init --recursive
  python3 tools/audit-studio-menu-actions.py

This is a structural audit, not proof that external Roblox services work.
"""
from pathlib import Path
import re
import sys

ROOT = Path(__file__).resolve().parents[1]
ENGINE = ROOT / "engine" / "rustudio"
UI = ENGINE / "src" / "studio_ui.rs"
ACTIONS = ENGINE / "src" / "studio_actions.rs"

for path in (UI, ACTIONS):
    if not path.is_file():
        sys.exit(f"Missing {path}. Initialize engine/rustudio first.")

ui = UI.read_text(encoding="utf-8")
actions = ACTIONS.read_text(encoding="utf-8")

menu_names = ("FILE", "EDIT", "VIEW", "PLUGINS", "TEST", "WINDOW", "HELP")
missing_menus = [name for name in menu_names if not re.search(
    rf"pub const {name}:\s*&\[M\]\s*=", ui
)]
if missing_menus:
    sys.exit("Missing menu definitions: " + ", ".join(missing_menus))

# Extract the literal action ID from each menu entry. Nested submenu entries
# are included because the scan covers each complete menu constant body.
menu_actions = set()
for name in menu_names:
    start = re.search(rf"pub const {name}:\s*&\[M\]\s*=\s*&\[", ui)
    if not start:
        continue
    next_menu = re.search(r"\npub const [A-Z_]+:\s*&\[M\]", ui[start.end():])
    end = start.end() + next_menu.start() if next_menu else len(ui)
    block = ui[start.start():end]
    menu_actions.update(re.findall(r'\bI\(\s*"[^"]*"\s*,\s*"[^"]*"\s*,\s*"([^"]+)"\s*\)', block))

state_start = actions.find("pub fn action_state")
dispatch_start = actions.find("fn ui_action_here")
if state_start < 0 or dispatch_start < 0:
    sys.exit("Could not locate action_state or ui_action_here in studio_actions.rs.")

state_body = actions[state_start:dispatch_start]
dispatch_body = actions[dispatch_start:]
# Restrict dispatch body to its first match block, ending at the next method.
dispatch_end = re.search(r"\n    (?:pub )?fn ", dispatch_body[1:])
if dispatch_end:
    dispatch_body = dispatch_body[:dispatch_end.start() + 1]

missing_state = sorted(a for a in menu_actions if f'"{a}"' not in state_body)
missing_dispatch = sorted(a for a in menu_actions if f'"{a}"' not in dispatch_body)

print(f"Menus found: {', '.join(n.title() for n in menu_names)}")
print(f"Unique menu action IDs: {len(menu_actions)}")
print(f"Action-state references found: {len(menu_actions) - len(missing_state)}/{len(menu_actions)}")
print(f"Dispatch references found: {len(menu_actions) - len(missing_dispatch)}/{len(menu_actions)}")

failed = False
if missing_state:
    failed = True
    print("Missing action-state references:")
    print("  " + ", ".join(missing_state))
if missing_dispatch:
    failed = True
    print("Missing dispatch references:")
    print("  " + ", ".join(missing_dispatch))

if failed:
    sys.exit(1)

print("Structural menu/action audit passed.")
print("Note: runtime behavior, platform gates, plugin availability, and Roblox cloud services still require separate tests.")
