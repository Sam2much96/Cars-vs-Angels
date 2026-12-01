extends Node3D
## Spawns the civilians at the web version's spawn points (game.ts' NPC_SPAWNS),
## moved onto the nearest walkable cell, and lists them in Game.npcs.

@export var npc_scene: PackedScene

const SPAWNS := [
	Vector3(-90, 0.5, 40), Vector3(20, 0.5, -20), Vector3(-50, 0.5, -60),
	Vector3(60, 0.5, 30), Vector3(-30, 0.5, 70), Vector3(10, 0.5, 50),
]


func _ready() -> void:
	Game.npcs.clear()
	for spawn in SPAWNS:
		var npc: Node3D = npc_scene.instantiate()
		add_child(npc)
		npc.global_position = _safe_spawn(spawn)
		Game.npcs.append(npc)
		npc.tree_exiting.connect(func(): Game.npcs.erase(npc))


## The spawn moved onto the nearest walkable cell. The web version's spawn at
## (-50, -60) is inside a large building, so search further than snap_to_walkable's
## default, and fall back to a random walkable point.
func _safe_spawn(spawn: Vector3) -> Vector3:
	var grid: NavGrid = Game.nav_grid
	if grid == null:
		return spawn
	var p := grid.snap_to_walkable(spawn, 30)
	if not grid.is_walkable(grid.to_cell(p)):
		p = grid.random_walkable_point(npc_area(), spawn.y)
	return p


static func npc_area() -> Rect2:
	return preload("res://features/npcs/npc.gd").CITY


## Civilians still alive.
func alive() -> Array:
	return Game.npcs.filter(func(n): return is_instance_valid(n) and not n.is_dead)
