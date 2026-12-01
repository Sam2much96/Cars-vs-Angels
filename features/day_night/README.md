# Day/night cycle

`features/day_night/day_night_cycle.gd`, on the `WorldEnvironment` node of `MainScene.tscn`.

Port of the web version's `src/Level/Daynightcycle.ts`. It replaces the Godot 3 port's
`WorldWeather.gd`, which picked one of the three skies at random when the game started.

`time_of_day` runs from 0 to 1 over `day_duration` (300 s, a five-minute day), starting at
0.25 (6:00). 0 is midnight and 0.5 is noon.

## Sun

The `DirectionalLight3D` circles overhead in the X/Y plane: below the horizon at midnight,
rising at 0.25, straight up at noon, setting at 0.75. It is hidden while below the horizon.

## Light

The sun's energy and the environment's ambient energy ease between four levels, with the
same phase boundaries as `lerpPhase`:

| Time | Phase | Sun | Ambient |
|---|---|---|---|
| 0.00 – 0.20 | night | 0 | 0.03 |
| 0.20 – 0.30 | night → dawn | 0 → 0.2 | 0.03 → 0.27 |
| 0.30 – 0.45 | dawn → day | 0.2 → 1 | 0.27 → 1 |
| 0.45 – 0.55 | day | 1 | 1 |
| 0.55 – 0.70 | day → dusk | 1 → 0.2 | 1 → 0.27 |
| 0.70 – 0.80 | dusk → night | 0.2 → 0 | 0.27 → 0.03 |
| 0.80 – 1.00 | night | 0 | 0.03 |

The web version's three.js intensities (directional 5 and ambient 1.5 at midday) are scaled
so midday is 1.0. The sky's brightness follows the ambient level, from 35 % at night.

## Sky

| Time | Sky | HDR |
|---|---|---|
| before 0.20 | night | `kloppenheim_07_puresky_1k.hdr` |
| 0.20 – 0.55 | day | `autumn_field_puresky_1k.hdr` |
| 0.55 – 0.70 | dusk | `mud_road_puresky_1k.hdr` |
| from 0.70 | night | `kloppenheim_07_puresky_1k.hdr` |

The panorama is swapped on the environment's `PanoramaSkyMaterial`, which also lights the
scene, as the web version set both `scene.background` and `scene.environment`.

## Other systems

- `time_string()` returns the in-game time as `HH:MM` (`getTimeString`). The HUD clock shows
  the device's time, as the web HUD does.
- `rain_amount()` is how hard it should rain, 0 to 1: it fades in from 0.55, peaks from 0.65
  to 0.72 and fades out by 0.80. The rain feature reads it.
- The node is in the `day_night` group.
