extends Node3D
## Spawns angels and keeps Game.angels up to date.
##
## Port of the web version's src/Characters/AngelSpawner.ts. Angels only appear
## when a mission asks for them, as in the web game: `spawn_wave()` puts one at
## each of the five spawn points, `spawn(id, position)` places a single one, and
## `clear()` removes them all quietly.

@export var angel_scene: PackedScene

## AngelSpawner.ts' SPAWN_POINTS.
const WAVE_SPAWNS := [
	Vector3(-80, 4, 60), Vector3(30, 4, 20), Vector3(-40, 4, -80),
	Vector3(90, 4, 50), Vector3(-150, 4, -40),
]


func _ready() -> void:
	add_to_group("angel_spawner")
	Game.angels.clear()


## One angel at each wave spawn point; returns them.
func spawn_wave() -> Array:
	var spawned := []
	for i in WAVE_SPAWNS.size():
		spawned.append(spawn("angel-%d" % i, WAVE_SPAWNS[i]))
	return spawned


## One angel at `position`, moved onto the nearest walkable cell.
func spawn(angel_id: String, position: Vector3) -> Node3D:
	var angel: Node3D = angel_scene.instantiate()
	angel.id = angel_id
	add_child(angel)
	var spot := position
	if Game.nav_grid:
		spot = Game.nav_grid.snap_to_walkable(position, 30)
	angel.global_position = Vector3(spot.x, position.y, spot.z)
	Game.angels.append(angel)
	return angel


## Removes every angel without effects or events (mission cleanup).
func clear() -> void:
	for angel in Game.angels.duplicate():
		if is_instance_valid(angel):
			angel.silent_remove()
	Game.angels.clear()


## Angels still alive.
func alive() -> Array:
	return Game.angels.filter(func(a): return is_instance_valid(a) and not a.is_dead)
