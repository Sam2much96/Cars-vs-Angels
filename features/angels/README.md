# Angels

`features/angels/`: `angel.tscn` (script `angel.gd`) is one angel, `death_fx.tscn` its death
effect, and `angels.tscn` (script `angels.gd`) the spawner, instanced in `MainScene.tscn` as
`Angels`.

Port of the web version's `src/Characters/Enemy.ts`, `src/Characters/AngelSpawner.ts` and
`src/FX/AngelDeathFX.ts`.

Angels only appear when a mission calls for them, as in the web game: there are none in the
city at the start.

## The angel

| | Behaviour | Web |
|---|---|---|
| Model | `angel.glb`, a "biblically accurate" ring angel, playing its one animation on a loop | `BiblicallyAcurateAngel.glb` |
| Glow | every material gets a yellow (`#FFE060`) emission at 0.6, and a yellow `OmniLight3D` (range 30 m) pulses `1.5 ± 0.6` | `emissive`, `PointLight(0xffe060, 4, 30)` |
| Height | floats at 4 m | `FLOAT_Y` |
| Hunting | follows the player, or the car while driving, along nav-grid paths at 6 m/s, re-planning every 1.5 s, and stops (facing them) 7 m away | `MOVE_SPEED`, `REPATH_INTERVAL`, `FOLLOW_DIST` |
| Health | 100 | `health` |
| Rammed by the car | above 3 m/s: `min(100, speed × 10)` damage and a knock-back | `collide` with `carBody` |
| Kicked or shot | `take_hit(damage, direction)`: damage and a 3 m/s knock-back for 0.5 s | `angel-hit` |
| Touching the player | shoves the player away and costs 5 health (at most once a second) | `collide` with the player body |
| Falls below -15 m | dies | `VOID_Y` |
| Death | the death effect, then `Game.angel_defeated(id)` | `_despawn` |

`silent_remove()` removes an angel with no effect or event, for mission cleanup
(`silentRemove`).

## Death effect

`death_fx.tscn` (`AngelDeathFX.ts`): the screen flashes pale gold (`#FFF8CC` at 85 %,
fading in 0.5 s), and 80 golden additive sparks burst out at 4–13 m/s in every direction,
fall under a light gravity (6 m/s²) and fade over 1.6 s. The sparks are a one-shot
`CPUParticles3D`, which the Compatibility renderer supports.

## Spawner

`angels.gd` (`AngelSpawner.ts`), in the `angel_spawner` group:

| Method | Does |
|---|---|
| `spawn_wave()` | one angel at each of the five spawn points: (-80, 60), (30, 20), (-40, -80), (90, 50), (-150, -40) |
| `spawn(id, position)` | one angel, moved onto the nearest walkable cell |
| `clear()` | removes every angel quietly |
| `alive()` | the angels still alive |

`Game.angels` lists the current angels.

## Physics

Angels are `CharacterBody3D`s on physics layer 4, like the civilians, which the car does not
collide with; a tall `Sensor` area (reaching the ground under the floating angel) detects
the car ramming it. In the web version the 5 000 kg car simply knocks the 10 kg angel away.

## Model file

`BiblicallyAcurateAngel.glb` uses meshopt compression (`EXT_meshopt_compression`), which
Godot's glTF importer does not read. `angel.glb` is the same model re-exported through
Blender without compression.
