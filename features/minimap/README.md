# Minimap

`features/minimap/minimap.tscn` (script `minimap.gd`, shader `round.gdshader`), instanced in
`MainScene.tscn` as `Minimap`.

Port of the web version's `src/Minimap/Minimap.ts`: a round radar, 200 px across, in the
bottom-left corner, showing the city from above within 150 m of the player.

- **Turned with the camera:** the map rotates so the camera's forward direction is always
  up, marked by a ▲ at the top; the player is the white arrow in the middle.
- **Blips:**

  | Colour | Shows |
  |---|---|
  | red | the car |
  | blue | the player (while on foot) |
  | yellow | angels |
  | pink | civilians, only during the Eliminate Targets mission |

  A blip further away than the map's rim becomes a small arrow on the rim, pointing toward it.
- **Look:** a light rim and a dark outer ring around the circle, as the web CSS draws.

## How it renders

The web version renders the scene from an orthographic camera into a render target, reads
the pixels back to the CPU, flips them, and copies them into an image each time. Here a
`SubViewport` with an orthographic `Camera3D` (300 m across, 200 m above the player) is shown
directly as a `ViewportTexture`, clipped to a circle by `round.gdshader`. Its
`render_target_update_mode` is set to *update once* every `render_every` frames, so the map
re-renders every 2nd frame (every 6th on mobile) while the blips move every frame.

The rain is on visual layer 2, which the minimap's camera does not draw.

## Tuning (exported on the node)

| Property | Default | Web |
|---|---|---|
| `map_range` | 150 m | `mapRange` |
| `texture_size` / `mobile_texture_size` | 256 / 128 px | `TEX_SIZE` |
| `render_every` / `mobile_render_every` | 2 / 6 frames | `RENDER_EVERY` |
