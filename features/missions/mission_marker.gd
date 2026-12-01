class_name MissionMarker
extends Node3D
## A mission's start marker: a pulsing glowing disc, a rotating ring, a light beam
## and a floating label. Stepping (or driving) into it starts the mission.
## Port of the web version's src/Missions/MissionMarker.ts.

const LABEL_FONT := preload("res://resources/Font/PricedownBl-Regular 900.ttf")

var mission_id: String
var radius: float
var color: Color

var _disc: MeshInstance3D
var _ring: MeshInstance3D
var _time := 0.0


func _init(p_mission_id: String, p_radius := 5.0, p_color := Color(1, 1, 0), label := "") -> void:
	mission_id = p_mission_id
	radius = p_radius
	color = p_color
	name = "Marker_" + p_mission_id

	var disc_mesh := CylinderMesh.new()
	disc_mesh.top_radius = radius
	disc_mesh.bottom_radius = radius
	disc_mesh.height = 0.15
	_disc = _part(disc_mesh, 0.55)

	var ring_mesh := TorusMesh.new()
	ring_mesh.inner_radius = radius
	ring_mesh.outer_radius = radius + 0.5
	_ring = _part(ring_mesh, 0.8)
	_ring.scale = Vector3(1.0, 0.1, 1.0)

	var beam_mesh := CylinderMesh.new()
	beam_mesh.top_radius = 0.15
	beam_mesh.bottom_radius = 0.15
	beam_mesh.height = 20.0
	var beam := _part(beam_mesh, 0.2)
	beam.position.y = 10.0

	if label != "":
		var text := Label3D.new()
		text.text = label
		text.font = LABEL_FONT
		text.font_size = 96
		text.pixel_size = 0.02
		text.modulate = color
		text.outline_modulate = Color.BLACK
		text.outline_size = 24
		text.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		text.no_depth_test = true
		text.position.y = 22.0
		add_child(text)


func _part(mesh: Mesh, alpha: float) -> MeshInstance3D:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.albedo_color = Color(color, alpha)
	var part := MeshInstance3D.new()
	part.mesh = mesh
	part.material_override = material
	part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(part)
	return part


## Pulses the marker and calls `on_enter(mission_id)` while `player_position` is inside it.
func update_marker(delta: float, player_position: Vector3, on_enter: Callable) -> void:
	if not visible:
		return
	_time += delta * 2.0
	_disc.material_override.albedo_color.a = 0.3 + absf(sin(_time)) * 0.35
	var pulse := 1.0 + sin(_time * 1.5) * 0.06
	_disc.scale = Vector3(pulse, 1.0, pulse)
	_ring.rotation.y += 0.3 * delta
	if Mission.flat_distance(global_position, player_position) < radius:
		on_enter.call(mission_id)
