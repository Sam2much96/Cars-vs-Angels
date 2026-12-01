extends CanvasLayer
## A round radar in the bottom-left corner: the city from above, turned so the
## camera's forward direction points up, with blips for the car, the player,
## the angels and (during Eliminate Targets) the civilians.
##
## Port of the web version's src/Minimap/Minimap.ts. The web version renders into a
## texture, reads the pixels back and copies them to a canvas; here a SubViewport
## with an orthographic camera is shown directly, re-rendered every few frames.

## World metres from the centre to the rim (Minimap.ts' mapRange).
@export var map_range := 150.0
@export var texture_size := 256
@export var mobile_texture_size := 128
## Frames between re-renders of the map (blips move every frame).
@export var render_every := 2
@export var mobile_render_every := 6

const CAR_COLOR := Color("ff4444")
const PLAYER_COLOR := Color("44aaff")
const ANGEL_COLOR := Color("eeff33")
const NPC_COLOR := Color("ff66aa")
## Visual layer 2 is hidden from the map (the rain).
const HIDDEN_LAYER := 2

var _frame := 0

@onready var _viewport: SubViewport = $Viewport
@onready var _camera: Camera3D = $Viewport/Camera
@onready var _blips: Control = $Frame/Blips


func _ready() -> void:
	var size := mobile_texture_size if Game.is_mobile else texture_size
	_viewport.size = Vector2i(size, size)
	_camera.size = map_range * 2.0
	_camera.cull_mask = 0xFFFFF & ~(1 << (HIDDEN_LAYER - 1))
	if Game.is_mobile:
		render_every = mobile_render_every
	_blips.draw.connect(_draw_blips)


func _process(_delta: float) -> void:
	_frame += 1
	var centre := Game.focus_position()
	var forward := _forward()
	# Top-down: the camera looks straight down, with `forward` as the top of the image.
	var up := Vector3.UP
	var right := forward.cross(up)
	_camera.global_transform = Transform3D(Basis(right, forward, up), centre + Vector3.UP * 200.0)
	if _frame % render_every == 0:
		_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE
	_blips.queue_redraw()


## The camera's forward direction, flattened onto the ground.
func _forward() -> Vector3:
	if Game.camera == null:
		return Vector3.FORWARD
	var f := -Game.camera.global_transform.basis.z
	f.y = 0.0
	return f.normalized() if f.length() > 0.001 else Vector3.FORWARD


func _blip_list() -> Array:
	var list := []
	if Game.vehicle:
		list.append([Game.vehicle.global_position, CAR_COLOR])
	if Game.player and not Game.is_driving():
		list.append([Game.player.global_position, PLAYER_COLOR])
	for angel in Game.angels:
		if is_instance_valid(angel) and not angel.is_dead:
			list.append([angel.global_position, ANGEL_COLOR])
	var missions := get_tree().get_first_node_in_group("missions")
	var active: Mission = missions.get_active() if missions else null
	if active and active.id == "kill-npcs":
		for npc in Game.npcs:
			if is_instance_valid(npc) and not npc.is_dead:
				list.append([npc.global_position, NPC_COLOR])
	return list


func _draw_blips() -> void:
	var half := _blips.size.x * 0.5
	var centre := Vector2(half, half)
	var forward := _forward()
	var right := forward.cross(Vector3.UP)
	var focus := Game.focus_position()
	for blip in _blip_list():
		var d: Vector3 = blip[0] - focus
		var p := centre + Vector2(d.dot(right), -d.dot(forward)) / map_range * half
		var color: Color = blip[1]
		var edge := half - 10.0
		if p.distance_to(centre) > edge:
			# Off the map: an arrow on the rim pointing toward it.
			var angle := (p - centre).angle()
			var tip := centre + Vector2.from_angle(angle) * edge
			var points := PackedVector2Array([Vector2(0, -6), Vector2(5, 4), Vector2(-5, 4)])
			var xf := Transform2D(angle + PI / 2.0, tip)
			_blips.draw_colored_polygon(xf * points, color)
		else:
			_blips.draw_circle(p, 4.0, color)
			_blips.draw_arc(p, 4.0, 0.0, TAU, 12, Color(0, 0, 0, 0.6), 1.0)
	# The player: a white arrow pointing up (the camera's forward direction).
	var arrow := PackedVector2Array([Vector2(0, -8), Vector2(5, 5), Vector2(-5, 5)])
	var at := Transform2D(0.0, centre)
	_blips.draw_colored_polygon(at * arrow, Color.WHITE)
	_blips.draw_polyline(at * PackedVector2Array([Vector2(0, -8), Vector2(5, 5), Vector2(-5, 5), Vector2(0, -8)]),
		Color(0, 0, 0, 0.8), 1.5)
	_blips.draw_string(ThemeDB.fallback_font, Vector2(half - 5, 14), "▲", HORIZONTAL_ALIGNMENT_LEFT, -1, 10,
		Color(1, 1, 1, 0.7))
