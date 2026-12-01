extends Mission
## Scout the City: reach checkpoint A, then B, within three minutes ($3 000).
## Port of src/Missions/ScoutMission.ts: each checkpoint is a cyan disc, moved
## onto a walkable cell, reached within 8 m.

const CHECKPOINTS := [
	{"position": Vector3(-60, 2, -40), "label": "Checkpoint A"},
	{"position": Vector3(30, 2, 80), "label": "Checkpoint B"},
]
const REACH := 8.0

var _current := 0
var _targets: Array[Vector3] = []
var _discs: Array[MeshInstance3D] = []


func _init() -> void:
	super("scout-city-1", "Scout the City", 3000)
	time_limit = 180.0
	for checkpoint in CHECKPOINTS:
		add_objective("Reach " + checkpoint.label)


func _on_start() -> void:
	_current = 0
	_targets.clear()
	_discs.clear()
	for checkpoint in CHECKPOINTS:
		var pos: Vector3 = checkpoint.position
		if Game.nav_grid:
			pos = Game.nav_grid.snap_to_walkable(pos)
		_targets.append(pos)
		_discs.append(_make_disc(pos))


func _update(_delta: float) -> void:
	if _current >= _targets.size():
		return
	if flat_distance(Game.focus_position(), _targets[_current]) < REACH:
		complete_objective_at(_current)
		_discs[_current].queue_free()
		_current += 1


func _on_end() -> void:
	for disc in _discs:
		if is_instance_valid(disc):
			disc.queue_free()
	_discs.clear()


func _make_disc(pos: Vector3) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = REACH * 0.9
	mesh.bottom_radius = REACH * 0.9
	mesh.height = 0.25
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = Color(0, 0.8, 1, 0.5)
	var disc := MeshInstance3D.new()
	disc.mesh = mesh
	disc.material_override = material
	manager.add_child(disc)
	disc.global_position = pos
	return disc
