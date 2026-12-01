extends CanvasLayer
## The pause menu: ☰ button (or Esc), debug overlays, save, load, resume.
##
## Port of the web version's src/UI/PauseMenu.tsx, with the FPS counter, physics
## debug view and save/load handlers from game.ts.

const SAVE_PATH := "user://cva-save.json"
const DEBUG_COLOR := Color(0.2, 1.0, 0.4)

var is_open := false
var fps_overlay := false
var physics_debug := false

var _frame := 0
var _fps_count := 0
var _fps_timer := 0.0
var _debug_meshes: Array[MeshInstance3D] = []
var _captured_before := false

@onready var _menu: Control = $Menu
@onready var _fps_label: Label = $FPSLabel
@onready var _fps_button: Button = $Menu/Panel/Box/FPSOverlay
@onready var _physics_button: Button = $Menu/Panel/Box/PhysicsDebug
@onready var _save_button: Button = $Menu/Panel/Box/Save
@onready var _message: Label = $Menu/Panel/Box/Message


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_menu.hide()
	_fps_label.hide()
	$Open.pressed.connect(toggle)
	_fps_button.pressed.connect(func(): set_fps_overlay(not fps_overlay))
	_physics_button.pressed.connect(func(): set_physics_debug(not physics_debug))
	_save_button.pressed.connect(func():
		save_game()
		_flash_message("Saved!"))
	$Menu/Panel/Box/Load.pressed.connect(func():
		if load_game():
			_flash_message("Loaded!")
		else:
			_flash_message("No save yet"))
	$Menu/Panel/Box/Resume.pressed.connect(toggle)
	_refresh_buttons()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		toggle()
		get_viewport().set_input_as_handled()


## Opens or closes the menu. The game pauses while it is open.
func toggle() -> void:
	is_open = not is_open
	_menu.visible = is_open
	get_tree().paused = is_open
	if is_open:
		_captured_before = Input.mouse_mode == Input.MOUSE_MODE_CAPTURED
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif _captured_before:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED


func _process(delta: float) -> void:
	_frame += 1
	_fps_count += 1
	_fps_timer += delta
	if _fps_timer >= 1.0:
		# game.ts' FPS counter line.
		_fps_label.text = "FPS: %d | Delta: %.1fms | Bodies: %d | Frame: %d" % [
			_fps_count, delta * 1000.0,
			Performance.get_monitor(Performance.PHYSICS_3D_ACTIVE_OBJECTS), _frame]
		_fps_count = 0
		_fps_timer = 0.0


# ── Debug overlays ───────────────────────────────────────────────────────────

func set_fps_overlay(on: bool) -> void:
	fps_overlay = on
	_fps_label.visible = on
	_refresh_buttons()


## Draws every collision shape as a green wireframe (the web version's cannon-es-debugger).
func set_physics_debug(on: bool) -> void:
	physics_debug = on
	for mesh in _debug_meshes:
		if is_instance_valid(mesh):
			mesh.queue_free()
	_debug_meshes.clear()
	if on:
		var material := StandardMaterial3D.new()
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.albedo_color = DEBUG_COLOR
		for shape in get_tree().current_scene.find_children("*", "CollisionShape3D", true, false):
			if shape.shape == null or shape.disabled:
				continue
			var mesh := MeshInstance3D.new()
			mesh.mesh = _wireframe(shape.shape.get_debug_mesh())
			mesh.material_override = material
			mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			shape.add_child(mesh)
			_debug_meshes.append(mesh)
	_refresh_buttons()


## Keeps only the line surfaces of a shape's debug mesh (Godot's debug meshes also
## have filled faces, which would paint the whole ground).
static func _wireframe(debug_mesh: ArrayMesh) -> ArrayMesh:
	var lines := ArrayMesh.new()
	for i in debug_mesh.get_surface_count():
		if debug_mesh.surface_get_primitive_type(i) == Mesh.PRIMITIVE_LINES:
			lines.add_surface_from_arrays(Mesh.PRIMITIVE_LINES, debug_mesh.surface_get_arrays(i))
	return lines


func _refresh_buttons() -> void:
	_fps_button.text = "FPS Overlay    " + ("● ON" if fps_overlay else "○ OFF")
	_physics_button.text = "Physics Debug    " + ("● ON" if physics_debug else "○ OFF")
	for button in [_fps_button, _physics_button]:
		var on: bool = (button == _fps_button and fps_overlay) or (button == _physics_button and physics_debug)
		button.add_theme_color_override("font_color", Color("44ff88") if on else Color.WHITE)


# ── Save and load ────────────────────────────────────────────────────────────

## Saves cash, health, and where the player and the car are (game.ts' save-game).
func save_game() -> void:
	var data := {
		"cash": Game.cash,
		"health": Game.health,
		"playerPos": _vec(Game.player.global_position) if Game.player else null,
		"vehiclePos": _vec(Game.vehicle.global_position) if Game.vehicle else null,
		"items": Game.inventory.get_all_items(),
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))


## Restores the last save; false if there is none (game.ts' load-game).
func load_game() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var data = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH))
	if typeof(data) != TYPE_DICTIONARY:
		push_error("Failed to load save data")
		return false
	Game.cash = int(data.get("cash", Game.cash))
	Game.health = int(data.get("health", Game.health))
	if data.get("items") is Dictionary:
		Game.inventory.clear()
		for item in data.items:
			Game.inventory.add(item, int(data.items[item]))
	if Game.vehicle and data.get("vehiclePos") is Dictionary:
		if Game.is_driving():
			Game.vehicle.is_driving = false
		Game.vehicle.global_position = _unvec(data.vehiclePos)
		Game.vehicle.linear_velocity = Vector3.ZERO
		Game.vehicle.angular_velocity = Vector3.ZERO
	if Game.player and data.get("playerPos") is Dictionary:
		Game.player.global_position = _unvec(data.playerPos)
		Game.player.velocity = Vector3.ZERO
	return true


func _flash_message(text: String) -> void:
	_message.text = text
	get_tree().create_timer(2.0, true).timeout.connect(func(): _message.text = "")


static func _vec(v: Vector3) -> Dictionary:
	return {"x": v.x, "y": v.y, "z": v.z}


static func _unvec(d: Dictionary) -> Vector3:
	return Vector3(d.x, d.y, d.z)
