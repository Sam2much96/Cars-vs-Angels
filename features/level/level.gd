extends Node3D
## The city: ground, buildings and water, with their collisions.
##
## Port of the web version's src/Level/ground.ts, buildings.ts and water.ts.
## - Buildings collide through the `col_*` boxes authored in buildings_mesh.glb
##   (empties whose scale is the box size), as in buildings.ts. Their list is kept
##   in `col_boxes` for the navigation grid.
## - The ground mesh `Terrain.001` gets a concrete-grey material and a trimesh
##   collision (the web version used its bounding box).
## - water_mesh.glb also contains a copy of the ground, so only its `water_mesh`
##   node is kept, with an animated water shader.

const TERRAIN_MESH := "Terrain_001"  # "Terrain.001" in the glb; Godot imports "." as "_"
const WATER_MESH := "water_mesh"
const TERRAIN_COLOR := Color("7a7a7a")

## Draw the building collision boxes as wireframes (buildings.ts' debug flag).
@export var show_collision_boxes := false
@export var water_material: Material

## Every building collision box: {"position": Vector3, "size": Vector3, "basis": Basis}.
var col_boxes: Array[Dictionary] = []
## The `spawnpoint` empty authored in buildings_mesh.glb, if any.
var spawn_point := Vector3.ZERO

@onready var _ground: Node3D = $Ground
@onready var _buildings: Node3D = $Buildings
@onready var _water: Node3D = $Water


func _ready() -> void:
	Game.level = self
	_setup_ground()
	_setup_buildings()
	_setup_water()


func _setup_ground() -> void:
	var terrain := _ground.find_child(TERRAIN_MESH, true, false) as MeshInstance3D
	if terrain == null:
		push_warning("Level: no %s mesh in the ground model; the ground has no collision." % TERRAIN_MESH)
		return
	var material := StandardMaterial3D.new()
	material.albedo_color = TERRAIN_COLOR
	material.roughness = 0.9
	terrain.material_override = material
	terrain.create_trimesh_collision()


func _setup_buildings() -> void:
	var body := StaticBody3D.new()
	body.name = "BuildingCollision"
	add_child(body)
	var to_body := body.global_transform.affine_inverse()

	for node in _buildings.find_children("col_*", "Node3D", true, false):
		if node is MeshInstance3D:
			continue
		var xf: Transform3D = node.global_transform
		var size := xf.basis.get_scale().abs()
		var basis := xf.basis.orthonormalized()
		col_boxes.append({"position": xf.origin, "size": size, "basis": basis})

		var box := BoxShape3D.new()
		box.size = size
		var shape := CollisionShape3D.new()
		shape.name = node.name
		shape.shape = box
		shape.transform = to_body * Transform3D(basis, xf.origin)
		body.add_child(shape)
		if show_collision_boxes:
			_add_wireframe(xf.origin, size, basis)

	var spawn := _buildings.find_child("spawnpoint", true, false) as Node3D
	if spawn:
		spawn_point = spawn.global_position


func _setup_water() -> void:
	for child in _water.get_children():
		if child.name != WATER_MESH:
			child.queue_free()
	var surface := _water.find_child(WATER_MESH, true, false) as MeshInstance3D
	if surface and water_material:
		surface.material_override = water_material


func _add_wireframe(pos: Vector3, size: Vector3, basis: Basis) -> void:
	var mesh := BoxMesh.new()
	mesh.size = size
	var material := StandardMaterial3D.new()
	material.albedo_color = Color.GREEN
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color.a = 0.25
	var box := MeshInstance3D.new()
	box.mesh = mesh
	box.material_override = material
	add_child(box)
	box.global_transform = Transform3D(basis, pos)
