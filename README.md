# THE ESCAPE — Android Survival Prototype

A 3D survival prototype made with Godot 4.3. The player wakes inside an abandoned mountain cabin and must collect supplies and survive.

## Build an APK with GitHub Actions
1. Create an empty GitHub repository and upload the contents of this folder to its root.
2. Push the files to the repository.
3. Open **Actions → Build THE ESCAPE APK**. The workflow also supports manual runs through `workflow_dispatch`.
4. Download the `THE-ESCAPE-Android-APK` artifact from the completed run.

The workflow uses the Godot CI image with Android export support and exports a debug APK for ARM64. No signing key or API key is required for this debug build.

## Controls
- Android: on-screen movement and action buttons; drag the open screen area to look around.
- Keyboard: WASD, Shift, Space, E, C, Tab, F (food), R (water), H (medical supplies), F5 (save).

## Current scope
This is a playable first prototype: cabin start, generated forest and mountain surroundings, first/third-person camera toggle, movement, collectable supplies, survival stats, backpack, and local save. It is not the complete open-world game yet; online multiplayer, story chapters, detailed character customization, and final photorealistic asset packs are not included in this prototype.
