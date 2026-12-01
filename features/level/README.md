# Level: the city

`features/level/level.tscn` (script `level.gd`), instanced in `MainScene.tscn` as `Level`.

The web version's city (lower Manhattan: Battery Park, Wall Street, the harbour), which
replaces the Godot 3 port's `scenes/citymap.tscn` in the main scene. The old map is left in
the project but is no longer used. Every mission, spawn point and pickup coordinate below
comes from the web version and assumes this map.

Port of `src/Level/ground.ts`, `buildings.ts` and `water.ts`.

## Models

| File | Contents |
|---|---|
| `ground_mesh.glb` | 261 meshes: roads, pavements, parks, piers and the flat `Terrain.001` ground plane at y = 0 |
| `buildings_mesh.glb` | 159 building meshes, 123 `col_*` collision boxes and a `spawnpoint` empty |
| `water_mesh.glb` | the `water_mesh` surface (the file also repeats the ground, which is discarded) |

## Collision

- **Buildings:** each `col_*` empty in `buildings_mesh.glb` is a box whose world scale is its
  size, as in `buildings.ts`. `level.gd` turns them into `BoxShape3D`s on one `StaticBody3D`
  (`BuildingCollision`) and keeps their list in `Level.col_boxes`
  (`{position, size, basis}`), which the navigation grid uses.
- **Ground:** `Terrain.001` (imported as `Terrain_001`) gets a trimesh collision. The web
  version used the mesh's bounding box; the plane is flat, so both behave the same.
- Roads, parks and water have no collision of their own; they lie on or near the ground plane.

Set **`show_collision_boxes`** on the `Level` node to draw the building boxes as green
wireframes (the web version's `debug` flag).

## Materials

- The ground plane is concrete grey (`#7A7A7A`, roughness 0.9), as `ground.ts` sets it.
- The water uses `water.gdshader`: two scrolling wave layers perturb the normal, and the
  colour blends from deep green to shallow blue by a fresnel term. The web version planned
  three.js' `Water` shader (commented out in `water.ts`); this is a lighter equivalent that
  runs on the Compatibility renderer used by the web export. Tune `wave_scale`,
  `wave_speed`, `wave_strength` and the two colours on the material.

## Coordinates

Three.js and Godot are both right-handed with Y up, so the web version's positions carry
over unchanged. The car now spawns at the web spawn point **(-125, 2, 22)**.
