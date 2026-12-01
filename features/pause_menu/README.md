# Pause menu, save and load, debug overlays

`features/pause_menu/pause_menu.tscn` (script `pause_menu.gd`), instanced in
`MainScene.tscn` as `PauseMenu`.

Port of the web version's `src/UI/PauseMenu.tsx`, with the FPS counter, the physics debug
view and the `save-game` / `load-game` handlers from `game.ts`.

## The menu

Open it with **Esc** or the **☰** button in the top-left corner. Over a dimmed screen, a dark
panel with a gold top edge (`MENU`) holds:

| Button | Does |
|---|---|
| FPS Overlay ● ON / ○ OFF | shows the counter line under the ☰ button: `FPS: 60 \| Delta: 16.7ms \| Bodies: 8 \| Frame: 1234` (bodies = active physics objects) |
| Physics Debug ● ON / ○ OFF | draws every collision shape as a green wireframe (the web version's `cannon-es-debugger`) |
| Save Game | saves, and shows "Saved!" for 2 s |
| Load Game | loads the last save ("Loaded!", or "No save yet") |
| Resume | closes the menu (as does Esc again) |

The game **pauses** while the menu is open (the web version keeps running behind it). In
first-person mode the mouse is released while the menu is open and captured again on resume.

## Save file

`user://cva-save.json` (on the web, browser storage, as the web version's `localStorage` key
`cva-save`):

```json
{"cash": 6000, "health": 70, "playerPos": {"x": -112, "y": 0, "z": 22}, "vehiclePos": {"x": -125, "y": 0.3, "z": 22}, "items": {}}
```

`items` is the inventory (`Game.inventory`), which the web version does not save.

Loading restores the cash, the health, and puts the player and the car back where they were
(stopped; a player who was driving is left standing beside the car).

## Physics debug

The wireframes come from each `CollisionShape3D`'s `Shape3D.get_debug_mesh()`, keeping only
its line surfaces. They are built when the overlay is turned on, so they include whatever is
in the city at that moment (angels, civilians); turn it off and on again to refresh it.
