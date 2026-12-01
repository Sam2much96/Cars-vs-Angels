# Gems

`features/gems/gems.tscn` (script `gems.gd`), instanced in `MainScene.tscn` as `Gems`.

Port of the web version's `src/Level/Gems.ts`. Ten gems hover around the city, spinning
(1.5 rad/s) and bobbing (±0.4 m). Reaching one on foot or in the car (within 3 m, measured
flat) collects it: **+$1 000** and a quick green screen flash (`#AAFF44`, 0.6 opacity,
fading over 0.3 s). Collected gems do not come back until the game restarts.

| Gem positions (x, y, z) |
|---|
| (-80, 2, 50), (30, 2, -10), (-40, 2, -70), (90, 2, 40), (-20, 2, 90) |
| (60, 2, -50), (-120, 2, 20), (10, 2, 60), (-60, 2, -30), (50, 2, -100) |

The web version has an eleventh gem at (-109, 2, 22), beside the player's spawn, marked
"TEST — remove when done"; it is left out.

## Model

The gem is an emissive green (`#44FFAA`, emission 0.8, as `Gems.ts` sets it) octahedron
built in code. The web version's `gem.glb` (`SM_Icon_Gem_01`) is not used: its naming
follows Synty's POLYGON packs, which are paid assets, and the gamerl asset rules ask to leave
out anything unsure. To use your own model, replace `_make_gem_mesh()` with a loaded mesh.

## Tuning (exported on the node)

`reward` (1 000), `pickup_radius` (3), `bob_speed` (2), `bob_height` (0.4), `spin_speed`
(1.5), `gem_size` (0.45), `gem_color`.

## Other systems

- `collected(position)` is emitted when a gem is picked up.
- `remaining()` is the number of gems left.
