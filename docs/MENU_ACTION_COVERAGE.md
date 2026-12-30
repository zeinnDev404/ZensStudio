# ZensStudio menu and action coverage

ZensStudio targets the complete modern Roblox Studio workflow. The seven top-level menus are defined by the ruStudio engine in `src/studio_ui.rs`:

- File
- Edit
- View
- Plugins
- Test
- Window
- Help

Menu definitions are only the presentation layer. A menu command must also have:
1. an availability/check-state rule in `Editor::action_state`;
2. a real dispatch path in `Editor::ui_action_here` (or a documented delegated handler);
3. a working implementation for the current platform and project context.

## Audit

After initializing the ruStudio submodule, run:

```sh
git submodule update --init --recursive
python3 tools/audit-studio-menu-actions.py
```

The audit checks that every literal menu action ID is represented in the action-state and dispatch code. It is a structural guard against adding menu-only entries. It does **not** prove that a feature works end-to-end, that a platform-gated feature is available on Android, or that Roblox cloud services are connected.

## Completion standard

A feature is not complete merely because its menu item is visible or its action ID is present. Each command must be exercised in an appropriate runtime test. Commands requiring Roblox-hosted services (publishing, cloud save, collaboration, marketplace/plugin distribution, team testing, etc.) need their corresponding authenticated service integration; they must not be represented by fake local success.

## Android build sequence

1. Initialize the pinned ruStudio submodule.
2. Run `tools/apply-zensstudio-ui.sh`.
3. Run `python3 tools/audit-studio-menu-actions.py`.
4. Run the engine's Rust formatting, unit, and integration tests available in the Android build environment.
5. Build the first Android APK.
6. Test each menu and command on-device, recording unsupported or service-dependent cases rather than silently omitting them.

ZensStudio's parent repository must keep the engine patch reproducible. Do not edit or merge the `main` branch as part of this work.
