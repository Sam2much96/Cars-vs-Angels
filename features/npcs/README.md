# Civilians (NPCs)

`features/npcs/npcs.tscn` (script `npcs.gd`) spawns `npc.tscn` (script `npc.gd`); instanced
in `MainScene.tscn` as `NPCs`.

Port of the web version's `src/Characters/NPC.ts` and the NPC spawning in `game.ts`.

## Behaviour

- **Six civilians** spawn at the web version's points, moved onto the nearest walkable cell
  of the navigation grid: (-90, 40), (20, -20), (-50, -60), (60, 30), (-30, 70), (10, 50).
  The web point at (-50, -60) is inside a large building; the web version leaves that NPC
  stuck there, here it is moved to a free spot nearby.
- **Wandering:** each picks a random walkable point in the city (x -140 to 90, z -90 to 90),
  follows a nav-grid path to it at 3.5 m/s (next waypoint within 2.5 m), and picks a new one
  every 4 s, playing `walking` or `idle_breathe`.
- **Damage** (100 health):
  - hit by the car above 3 m/s: `min(100, speed × 12)` damage;
  - kicked or shot: `take_hit(damage, direction)` (they are in the `hittable` group);
  - otherwise a hit pushes them back briefly.
- **Death:** the body tumbles away as one rigid piece (a 70 kg sphere launched with the car's
  speed and a random spin, as `NPC.ts` does), `Game.npc_killed(id)` is emitted for the
  missions, and the body is removed after 4 s.

## Model

The civilians use the player's clothed MakeHuman character (`features/player/cj.glb`), each
with a random outfit tint, and about half with the light skin texture `light_skin.png` (the
web repo's `middleage_lightskinned_female_diffuse2.png`, a MakeHuman skin) instead of the
default one.

The web version uses `Female_Nude_Rigged.glb`, an unclothed female body, for its civilians,
whom one mission asks the player to kill. That model is not brought over; the clothed
character takes its place.

## Physics

- Civilians are on physics layer 4, which the car does not collide with: the web car weighs
  5 000 kg against a 60 kg civilian and ploughs through, while a Godot `CharacterBody3D` would
  stop the car dead. A `CarSensor` area detects the car instead.
- They are held at ground height (y = 0) rather than falling, as `NPC.ts` holds them at a fixed
  height: the ground has holes under the water they could otherwise drop through.

## Other systems

- `Game.npcs` lists the civilians; `npcs.gd`'s `alive()` returns the living ones.
- `npc.die(launch)` kills one directly.
