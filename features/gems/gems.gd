extends Node3D
## Collectable gems: spin, bob, and pay $1 000 when the player or the car reaches them.
##
## Port of the web version's src/Level/Gems.ts. The gem is an emissive green
## octahedron built in code (see README: the web version's gem.glb is not used).

signal collected(position: Vector3)

@export var reward := 1000
@export var pickup_radius := 3.0
@export var bob_speed := 2.0
@export var bob_height := 0.4
@export var spin_speed := 1.5
@export var gem_size := 0.45
@export var gem_color := Color("44ffaa")

## Gems.ts' SPAWN_POSITIONS, without the test gem it placed beside the player's spawn.
const SPAWNS := [
	Vector3(-80, 2, 50), Vector3(30, 2, -10), Vector3(-40, 2, -70), Vector3(90, 2, 40),
	Vector3(-20, 2, 90), Vector3(60, 2, -50), Vector3(-120, 2, 20), Vector3(10, 2, 60),
	Vector3(-60, 2, -30), Vector3(50, 2, -100),
]

var _gems: Array[MeshInstance3D] = []
var _elapsed := 0.0

@onready var _flash: ColorRect = $Flash/Rect


func _ready() -> void:
	var mesh := _make_gem_mesh()
	for spawn in SPAWNS:
		var gem := MeshInstance3D.new()
		gem.mesh = mesh
		gem.position = spawn
		gem.set_meta("base_y", spawn.y)
		add_child(gem)
		_gems.append(gem)


func _process(delta: float) -> void:
	_elapsed += delta
	var player := Game.player.global_position if Game.player and not Game.is_driving() else Vector3.INF
	var car := Game.vehicle.global_position if Game.is_driving() else Vector3.INF
	for gem in _gems.duplicate():
		var base_y: float = gem.get_meta("base_y")
		gem.rotation.y += spin_speed * delta
		gem.position.y = base_y + sin(_elapsed * bob_speed + base_y) * bob_height
		if _flat_distance(gem.global_position, player) < pickup_radius \
				or _flat_distance(gem.global_position, car) < pickup_radius:
			_collect(gem)


## Gems not yet collected.
func remaining() -> int:
	return _gems.size()


func _collect(gem: MeshInstance3D) -> void:
	_gems.erase(gem)
	collected.emit(gem.global_position)
	gem.queue_free()
	Game.add_cash(reward)
	# Green flash, fading out over 0.3 s.
	_flash.modulate.a = 1.0
	create_tween().tween_property(_flash, "modulate:a", 0.0, 0.3)


static func _flat_distance(a: Vector3, b: Vector3) -> float:
	if b == Vector3.INF:
		return INF
	return Vector2(a.x - b.x, a.z - b.z).length()


func _make_gem_mesh() -> ArrayMesh:
	# An octahedron, taller than wide, with flat faces.
	var r := gem_size * 0.6
	var h := gem_size
	var top := Vector3(0, h, 0)
	var bottom := Vector3(0, -h * 0.7, 0)
	var ring := [Vector3(r, 0, 0), Vector3(0, 0, r), Vector3(-r, 0, 0), Vector3(0, 0, -r)]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in 4:
		var a: Vector3 = ring[i]
		var b: Vector3 = ring[(i + 1) % 4]
		for tri in [[top, b, a], [bottom, a, b]]:
			for v in tri:
				st.add_vertex(v)
	st.generate_normals()
	var material := StandardMaterial3D.new()
	material.albedo_color = gem_color
	material.emission_enabled = true
	material.emission = gem_color
	material.emission_energy_multiplier = 0.8
	material.metallic = 0.3
	material.roughness = 0.2
	st.set_material(material)
	return st.commit()
