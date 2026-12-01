# Birds (and the dragon)

`features/birds/birds.tscn` (script `birds.gd`), instanced in `MainScene.tscn` as `Birds`.

Port of the web version's `src/Level/Birds.ts`. Eight birds (`bird.glb`, at 0.6× scale)
each fly a circle of their own over the city, facing along it and playing their `Flap`
animation on a loop:

| Centre (x, z) | Radius | Altitude | Speed (rad/s) | Start angle |
|---|---|---|---|---|
| (-50, 30) | 80 | 32 | 0.20 | 0.0 |
| (20, -40) | 65 | 38 | 0.28 | 1.1 |
| (-90, -60) | 55 | 26 | 0.35 | 2.3 |
| (70, 50) | 70 | 44 | 0.22 | 0.7 |
| (-20, 80) | 45 | 30 | 0.40 | 3.5 |
| (30, -20) | 90 | 50 | 0.18 | 1.9 |
| (-60, -30) | 60 | 36 | 0.30 | 4.2 |
| (50, 70) | 50 | 28 | 0.38 | 0.4 |

Edit `FLIGHTS` in `birds.gd` to add or move birds; `bird_scale` and `flap_animation` are
exported. `bird.glb` also has `Glide`, `Idle` and `Walk` animations.

## Dragon

`dragon.tscn` (script `dragon.gd`) is the port of `src/Characters/Dragon.ts`: `dragon.glb`
playing `Flap` (or `Idle` / `Walk`, set by `animation`). The web version has the class but
never places a dragon, so neither does this port; instance `dragon.tscn` to add one.
