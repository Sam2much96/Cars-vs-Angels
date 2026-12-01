extends Node3D
## Rain around the player, driven by the day/night cycle.
##
## Port of the web version's src/Level/Rain.ts:
## - `intensity` (0 to 1) eases toward the cycle's rain_amount() (fadeTo);
## - light rain is dots, which crossfade into streaks as it gets heavier;
## - the rain loop plays while it rains, at intensity × 0.6 volume.
## The drops are camera-facing quads that fall on the GPU (rain.gdshader), so
## nothing is moved per frame here.

@export var drop_count := 5000
@export var mobile_drop_count := 1500
@export var area := 200.0
@export var top := 80.0
@export var fall_speed := 45.0
@export var streak_length := 1.8
@export var streak_width := 0.035
## Light-rain dots are square quads of this size (Rain.ts' point size 0.18).
@export var dot_size := 0.18
## How fast intensity follows its target (Rain.ts' fadeTo speed).
@export var fade_speed := 0.8
@export var max_volume := 0.6
@export var shader: Shader

const DOT_OPACITY := 0.55
const STREAK_OPACITY := 0.55

var intensity := 0.0

var _dots: MeshInstance3D
var _streaks: MeshInstance3D
var _cycle: Node

@onready var sfx: AudioStreamPlayer = $Sound


func _ready() -> void:
	var count := mobile_drop_count if Game.is_mobile else drop_count
	_dots = _make_mesh(count, dot_size, dot_size)
	_streaks = _make_mesh(count, streak_length, streak_width)
	if sfx.stream:
		sfx.stream.loop = true
	_cycle = get_tree().get_first_node_in_group("day_night")


func _process(delta: float) -> void:
	var target: float = _cycle.rain_amount() if _cycle else 0.0
	fade_to(target, delta)
	var origin := Game.focus_position()
	for mesh in [_dots, _streaks]:
		mesh.material_override.set_shader_parameter("origin", origin)


## Eases the intensity toward `target` and updates the drops and the sound.
func fade_to(target: float, delta: float) -> void:
	if absf(target - intensity) < 0.001:
		intensity = target
	else:
		intensity += (target - intensity) * fade_speed * delta
	intensity = clampf(intensity, 0.0, 1.0)

	# Dots fade in to 0.45, then hand over to streaks between 0.45 and 0.65.
	var t := intensity
	var dot_opacity := 0.0
	var streak_opacity := 0.0
	if t < 0.45:
		dot_opacity = t / 0.45 * DOT_OPACITY
	elif t < 0.65:
		dot_opacity = (1.0 - (t - 0.45) / 0.20) * DOT_OPACITY
		streak_opacity = (t - 0.45) / 0.20 * STREAK_OPACITY
	else:
		streak_opacity = STREAK_OPACITY
	_set_opacity(_dots, dot_opacity)
	_set_opacity(_streaks, streak_opacity)

	if intensity <= 0.0:
		if sfx.playing:
			sfx.stop()
	else:
		if not sfx.playing:
			sfx.play()
		sfx.volume_db = linear_to_db(maxf(intensity * max_volume, 0.0001))


func _set_opacity(mesh: MeshInstance3D, opacity: float) -> void:
	mesh.visible = opacity > 0.01
	mesh.material_override.set_shader_parameter("opacity", opacity)


func _make_mesh(count: int, length: float, width: float) -> MeshInstance3D:
	# One quad (two triangles) per drop. Every vertex of a drop carries the same
	# home position; UV says which corner it is, and the shader places it.
	var corners := [Vector2(0, -1), Vector2(1, -1), Vector2(1, 1), Vector2(0, -1), Vector2(1, 1), Vector2(0, 1)]
	var rng := RandomNumberGenerator.new()
	var verts := PackedVector3Array()
	var uvs := PackedVector2Array()
	for i in count:
		var home := Vector3((rng.randf() - 0.5) * area, rng.randf() * top, (rng.randf() - 0.5) * area)
		for corner in corners:
			verts.append(home)
			uvs.append(corner)
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	# The shader moves every drop around the player, so never cull the mesh.
	mesh.custom_aabb = AABB(Vector3(-1e5, -1e3, -1e5), Vector3(2e5, 2e3, 2e5))

	var material := ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter("area", area)
	material.set_shader_parameter("top", top)
	material.set_shader_parameter("speed", fall_speed)
	material.set_shader_parameter("drop_length", length)
	material.set_shader_parameter("drop_width", width)
	material.set_shader_parameter("opacity", 0.0)

	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.material_override = material
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Visual layer 2: drawn by the main camera, hidden from the minimap's.
	instance.layers = 2
	instance.visible = false
	add_child(instance)
	return instance
