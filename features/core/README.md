# Core: shared context, events and score

`features/core/game.gd`, registered as the **`Game`** autoload.

Port of three pieces of the web version
([Cars-vs-Angels-web](https://github.com/Sam2much96/Cars-vs-Angels-web)):

| Web | Godot |
|---|---|
| `src/core/context.ts` — the `GameContext` object passed to every system | `Game.player`, `Game.vehicle`, `Game.camera`, `Game.level`, `Game.nav_grid`, `Game.angels`, `Game.npcs`, `Game.inventory` |
| `src/UI/ui-score.ts` — `uiStore` with `setCash` / `setHealth` | `Game.cash` and `Game.health` properties, which emit `cash_changed` / `health_changed` |
| `window.dispatchEvent(new CustomEvent(...))` | signals on `Game` |

## Events

| Signal | Web event | Emitted when |
|---|---|---|
| `cash_changed(value)` / `health_changed(value)` | `ui-update` | the score store changes |
| `vehicle_entered` / `vehicle_exited` | `vehicle-enter` / `vehicle-exit` | the player gets in or out of the car |
| `game_over` / `game_over_reset` | `game-over` / `game-over-reset` | the WASTED screen starts / ends |
| `angel_defeated(id)` | `angel-defeated` | an angel dies |
| `npc_killed(id)` | `npc-killed` | a civilian dies |
| `load_progress(percent, label)` | `load-progress` | the title screen's loading bar advances |
| `world_ready` | `human-loaded` | every system finished loading |
| `fps_mode_changed(active)` | `fps-mode-enter` / `fps-mode-exit` | first-person mode toggles |

## Score

The game starts with **$0** and **75** health, as the web version's `game.ts` sets them.
`Game.add_cash(n)` adds a reward; `Game.reset_scores()` restores the starting values.

## Helpers

- `Game.is_driving()` — true while the player is in the car.
- `Game.focus_position()` — the car's position while driving, otherwise the player's; the
  camera, rain, minimap and mission markers follow this point.
- `Game.is_mobile` — true on Android/iOS (native or web), used to pick cheaper settings.

## HUD

`scenes/GameHUD.tscn` (`scripts/GameHUDv2.gd`) shows the clock (HH:MM:SS, every second),
the cash (`$1,234`, formatted like `toLocaleString()`) and the health, bound to these signals.
