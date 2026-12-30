# UI Zoom Controls

ZensStudio adds always-visible UI scale controls to the ruStudio top row:

- **−** runs the existing `zoom_out` action.
- The percentage button shows the current editor UI scale and runs `zoom_reset` when tapped.
- **+** runs the existing `zoom_in` action.

This changes the editor interface scale, not the 3D viewport camera zoom. The controls reuse ruStudio's existing zoom state, mode-specific persistence, layout invalidation, and keyboard shortcuts.

## Apply

After initializing the submodule:

```bash
git submodule update --init --recursive
bash tools/apply-ui-zoom-controls.sh
```

The patch is idempotent. It modifies only `engine/rustudio/src/studio_ribbon.rs` in the checked-out submodule. It does not build an APK; compile and Android runtime verification are still required.
