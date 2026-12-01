# Rain

`features/rain/rain.tscn` (script `rain.gd`, shader `rain.gdshader`), instanced in
`MainScene.tscn` as `Rain`.

Port of the web version's `src/Level/Rain.ts`, driven by the day/night cycle as
`DayNightCycle.setRain()` wires it there.

## Behaviour

- `intensity` (0–1) eases toward the cycle's `rain_amount()` at `fade_speed` 0.8 per second
  (`fadeTo`). So it rains each evening: fading in from 0.55, at its heaviest from 0.65 to
  0.72, gone by 0.80.
- **Light rain is dots, heavy rain is streaks**, with the web version's crossfade: dots fade
  in up to intensity 0.45, then hand over to streaks between 0.45 and 0.65. Both reach
  0.55 opacity, in pale blue `#AACCFF`.
- Drops fall at 45 m/s from 80 m, inside a 200 m square that stays centred on
  `Game.focus_position()` (the player or the car).
- **Sound:** `rain_loop.ogg` loops while it rains, at `intensity × 0.6` volume.

## Drops on the GPU

The web version moves 5 000 drops on the CPU every frame and re-uploads them. Here every
drop is a small quad whose vertices only hold its home position and start height; the
vertex shader makes it fall, wraps it back to the top at the ground, keeps the square
centred on the player and turns it to face the camera. Nothing is moved per frame in
GDScript.

Drops are quads rather than points and lines: Godot's Compatibility renderer (used by the web
export) draws lines 1 px wide, which disappear on screen. Dots are 0.18 m squares (the web
point size), streaks are 1.8 m long and 0.035 m wide.

## Tuning (exported on the node)

| Property | Default | Web |
|---|---|---|
| `drop_count` / `mobile_drop_count` | 5 000 / 1 500 | `new Rain(ctx, isMobile ? 1500 : 5000)` |
| `area`, `top` | 200 m, 80 m | `AREA`, spawn height |
| `fall_speed` | 45 m/s | `SPEED` |
| `streak_length`, `streak_width`, `dot_size` | 1.8, 0.035, 0.18 m | `STREAK_LEN`, —, point size |
| `fade_speed` | 0.8 | `fadeTo` speed |
| `max_volume` | 0.6 | `sfx.volume(intensity * 0.6)` |

## Sound file

The web version's `rain_loop.ogg` is Opus, which Godot does not decode, so it was
re-encoded to Ogg Vorbis (44.1 kHz stereo) for this port.

The drops are on visual layer 2, so the minimap does not draw them.
