# Cars vs Angels

A GTA-style 3D driving game in **Godot 4.7** (Compatibility renderer): drive a car through a
city, get out and walk, hunt angels, and complete missions.

This branch is the Godot 4 port of the Godot 3.5 game, with the features, textures and assets
of the web version ([Cars-vs-Angels-web](https://github.com/Sam2much96/Cars-vs-Angels-web),
Three.js + cannon-es) ported over. The main scene is `MainScene.tscn`.

## Features

Each feature lives in its own folder under `features/`, with its scripts, scenes, assets and a
README describing it and the web code it was ported from.

| Feature | Folder | Web source |
|---|---|---|
| Shared context, events, cash and health | [features/core](features/core/README.md) | `src/core/`, `src/UI/ui-score.ts` |
| City level: ground, buildings, water, collisions | [features/level](features/level/README.md) | `src/Level/ground.ts`, `buildings.ts`, `water.ts` |
| HUD: clock, cash, health | [features/hud](features/hud/README.md) | `src/UI/UI.tsx`, `styles.css` |
| Vehicle: driving, braking, flight mode, engine sound | [features/vehicle](features/vehicle/README.md) | `src/Vehicle/Vehicle.ts` |
| Third-person orbit camera | [features/camera](features/camera/README.md) | `src/Camera/CameraController.ts` |
| Player on foot: walking, car entry, flying kick, ragdoll | [features/player](features/player/README.md) | `src/Characters/Human.ts` |
| Day/night cycle: sun, light, sky | [features/day_night](features/day_night/README.md) | `src/Level/Daynightcycle.ts` |
| Rain: dots and streaks on the GPU, rain sound | [features/rain](features/rain/README.md) | `src/Level/Rain.ts` |
| Birds circling the city, and a dragon scene | [features/birds](features/birds/README.md) | `src/Level/Birds.ts`, `src/Characters/Dragon.ts` |
| Gems: spinning pickups worth $1 000 | [features/gems](features/gems/README.md) | `src/Level/Gems.ts` |
| Navigation grid: A* paths around buildings | [features/navigation](features/navigation/README.md) | `src/Nav/NavGrid.ts` |
| Civilians: wandering, run over, tumbling bodies | [features/npcs](features/npcs/README.md) | `src/Characters/NPC.ts` |
| Angels: glowing hunters, spawner, death burst | [features/angels](features/angels/README.md) | `src/Characters/Enemy.ts`, `AngelSpawner.ts`, `src/FX/AngelDeathFX.ts` |
| Missions: markers, HUD, four missions and four templates | [features/missions](features/missions/README.md) | `src/Missions/` |
| First-person shooter mode: two blasters, hit marker | [features/fps](features/fps/README.md) | `src/FPS/`, `src/UI/FPSOverlay.tsx` |
| Minimap: rotating radar with blips | [features/minimap](features/minimap/README.md) | `src/Minimap/Minimap.ts` |
| Title screen with loading bar | [features/title](features/title/README.md) | `src/UI/TitleScreen.tsx` |
| Pause menu: save, load, FPS counter, physics debug | [features/pause_menu](features/pause_menu/README.md) | `src/UI/PauseMenu.tsx`, `game.ts` |
| Game over: WASTED, death camera, respawn | [features/game_over](features/game_over/README.md) | `game.ts` `triggerGameOver`, `src/UI/GameOver.tsx` |
| Touch controls: floating joysticks, action buttons | [features/touch_controls](features/touch_controls/README.md) | `src/UI/Inputs/`, `src/UI/UI.tsx` |
| Voice lines with text-to-speech | [features/voice](features/voice/README.md) | `src/Dialogue/VoiceActor.ts` |
| Inventory: item store, saved with the game | [features/inventory](features/inventory/README.md) | `src/UI/Inventory/Inventory.ts` |
| Ads and audio focus: mute during ads and in the background | [features/ads](features/ads/README.md) | `game.ts`, `index.html` |
| Performance settings for desktop and mobile | [features/performance](features/performance/README.md) | `game.ts`, `src/core/scene.ts` |

## Controls

| Action | Keyboard / mouse |
|---|---|
| Drive / walk | W A S D or arrow keys |
| Brake | Space |
| Fly / land (in the car) | P / O |
| Orbit the camera | J L I K, or right mouse button + drag |
| Get in / out of the car | E |
| Flying kick | X |
| Start a mission | walk or drive into its coloured marker |
| First-person mode / fire / switch weapon | V / left mouse button / Q or Tab |
| Pause menu (save, load, debug) | Esc or the ☰ button |

On touch screens: the left half of the screen is a movement joystick, the right half a
camera joystick, with FPS / Enter / Fly / Land buttons in the bottom-right corner.

## Porting notes

- **Everything in the web game is here**, feature by feature, with the differences noted in
  each feature's README. The main ones: the player walks at 8 m/s rather than 80; the ragdoll
  uses pin joints; civilians use the clothed player character; flight turns off gravity for
  the car only; the game pauses while the menu is open; reaching 0 health ends in WASTED.
- **Assets left out** — a GTA San Andreas theme cover, an unclothed civilian model and two
  models named like paid Synty assets — are listed with their replacements at the end of
  [ASSETS.md](ASSETS.md).
- **Not ported because the web version has nothing there yet:** the dialogue box
  (`Dialogue.ts` is empty), the Ink story (`story.ink` is a sample nothing loads), rock
  spawning (`rockSpawner.ts` is empty) and the music playlist (its one track,
  `yekm_gta_sa_2.mp3`, is not in the web repo); the Godot port's own music player
  (`scenes/Music.tscn`) keeps playing its songs.
- The old Godot 3 map `scenes/citymap.tscn` and player `models/player/player_2.tscn` are left
  in the project but unused.

## Building

- **Play in the editor:** open the folder in Godot 4.7 and press Play.
- **Web build:** `godot --headless --export-release Web build/web/index.html` (the `Web` preset).
- **gamerl:** `gamerl.toml` builds the web game on every push to `main` (see `AGENTS.md`).

Asset sources and licenses are listed in [ASSETS.md](ASSETS.md).

---

## History

Cars Vs Aliens, a Mobile Game Made In Godot Engine, Ported From Unity

### To Do
(1) Add rock models
(2) Add Angel model
(3) Prototype a UI and Title-screen
(4) Update a Mobile build to itchIO and Playstore with admob ads testing
(5) Add some music from our downloaded music pack

### Testing Link
(1) https://play.google.com/store/apps/details?id=com.DefaultCompany.carsvsaliens
(2) https://play.google.com/apps/testing/com.DefaultCompany.carsvsaliens
(3) https://play.google.com/store/apps/details?id=com.DefaultCompany.carsvsaliens&hl=en&gl=US

### Site and Ads
(1) https://www.carsvsangels.site/app-ads.txt

### Credits
(1) "Human Base Mesh Male" (https://skfb.ly/osL8Z) by WillHenniker94 is licensed under Creative Commons Attribution (http://creativecommons.org/licenses/by/4.0/).

(2) Mapbox
