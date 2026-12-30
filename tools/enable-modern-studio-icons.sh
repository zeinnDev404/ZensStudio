#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
ENGINE="$ROOT/engine/rustudio"
SETTINGS="$ENGINE/crates/rustudio-core/src/rustudio_settings.rs"
MANIFEST="$ENGINE/crates/rustudio-addons/builtins/studio-icons/addon.toml"

if [[ ! -f "$SETTINGS" || ! -f "$MANIFEST" ]]; then
  echo "ruStudio submodule is missing or not initialized. Run: git submodule update --init --recursive" >&2
  exit 1
fi

python3 - "$SETTINGS" "$MANIFEST" <<'PY'
from pathlib import Path
import sys

settings = Path(sys.argv[1])
manifest = Path(sys.argv[2])

s = settings.read_text()
old = 'pub const DEFAULT_ICON_PACK: &str = "default";'
new = 'pub const DEFAULT_ICON_PACK: &str = "rustudio.studio-icons";'
if old in s:
    settings.write_text(s.replace(old, new, 1))
elif new not in s:
    raise SystemExit("Could not safely locate DEFAULT_ICON_PACK; no changes made.")

m = manifest.read_text()
old_platforms = 'platforms = ["desktop", "web"]'
new_platforms = 'platforms = ["desktop", "android", "web"]'
if old_platforms in m:
    manifest.write_text(m.replace(old_platforms, new_platforms, 1))
elif new_platforms not in m:
    raise SystemExit("Could not safely locate studio-icons platform list; inspect upstream changes.")
PY

echo "Modern Roblox Studio icon pack selected for ZensStudio."
echo "Icons load from locally available Roblox Studio content; they are not bundled by this script."
