# UI Zoom Controls

ZensStudio keeps editor UI scaling in the **View** menu, matching the Roblox Studio menu placement. The zoom actions are not placed beside Play, account, or other top-row controls.

The View menu exposes:
- **Zoom In** — `Ctrl+=`
- **Zoom Out** — `Ctrl+-`
- **Reset Zoom** — `Ctrl+0`

These actions reuse ruStudio's existing editor zoom state and behavior. They change the editor UI scale, not the 3D viewport camera zoom. When a script editor is active, ruStudio's existing action behavior adjusts script font size instead.

## Apply / verify

After initializing the submodule:

```bash
git submodule update --init --recursive
bash tools/apply-ui-zoom-controls.sh
```

The script verifies the three actions are present in the View menu and removes the earlier misplaced top-row controls if they were already applied. Compile and Android runtime verification are still required.
