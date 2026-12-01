extends Node3D
## First-person shooter mode: look, move, jump and shoot on foot.
##
## Port of the web version's src/FPS/FPSController.ts and WeaponConfig.ts, with
## the overlay of src/UI/FPSOverlay.tsx:
## - V toggles it (on foot); the mouse is captured and turns the view;
## - W A S D move at 10 m/s, Space jumps;
## - left click fires; the Blaster fires once per click, the Repeater while held;
## - Q or Tab switches weapon (the gun dips, swaps and comes back up);
## - shots hit angels, then civilians, then the world; hits flash the hit marker.

const WEAPONS := [
	{
		"name": "Blaster", "model": preload("res://features/fps/gun1.glb"),
		"damage": 25, "cooldown": 0.3, "spread": 0.01, "range": 100.0, "automatic": false,
		"sound": preload("res://features/fps/blaster.ogg"),
		"crosshair": preload("res://features/fps/crosshair.png"), "kick": 0.008,
	},
	{
		"name": "Repeater", "model": preload("res://features/fps/gun2.glb"),
		"damage": 15, "cooldown": 0.1, "spread": 0.025, "range": 80.0, "automatic": true,
		"sound": preload("res://features/fps/blaster_repeater.ogg"),
		"crosshair": preload("res://features/fps/crosshair-repeater.png"), "kick": 0.004,
	},
]
## Where the gun sits in front of the eye, and its size (WeaponConfig.ts).
const GUN_OFFSET := Vector3(0.22, -0.18, -0.55)
const GUN_SCALE := 0.3
const SWITCH_HALF := 0.12
const EYE_HEIGHT := 2.0
const MOVE_SPEED := 10.0
const JUMP_SPEED := 6.0
const GRAVITY := 20.0
const MOUSE_SENSITIVITY := 0.002
const STICK_YAW_SPEED := 2.0
const STICK_PITCH_SPEED := 1.5
const PITCH_LIMIT := PI / 2.1
## How close a shot must pass to an angel's / a civilian's centre to hit (FPSController.ts).
const ANGEL_HIT_RADIUS := 1.8
const NPC_HIT_RADIUS := 1.2

var active := false
## Right on-screen joystick while in this mode, written by the touch controls.
var look_axis := Vector2.ZERO

var _yaw := 0.0
var _pitch := 0.0
var _weapon := 0
var _pending_weapon := 0
var _switch_phase := ""       # "", "lowering", "raising"
var _switch_timer := 0.0
var _switch_offset := 0.0
var _cooldown := 0.0
var _recoil := 0.0
var _hit_marker := 0.0
var _flash := 0.0
var _trigger_held := false
var _guns: Array[Node3D] = []

@onready var _holder: Node3D = $Weapon
@onready var _muzzle: Sprite3D = $Weapon/Muzzle
@onready var _shoot_sound: AudioStreamPlayer = $ShootSound
@onready var _switch_sound: AudioStreamPlayer = $SwitchSound
@onready var _overlay: CanvasLayer = $Overlay
@onready var _crosshair: TextureRect = $Overlay/Crosshair
@onready var _hit: TextureRect = $Overlay/HitMarker
@onready var _weapon_name: Label = $Overlay/WeaponName
@onready var _touch: Control = $Overlay/Touch


func _ready() -> void:
	add_to_group("fps")
	for config in WEAPONS:
		var gun: Node3D = config.model.instantiate()
		gun.rotation = Vector3(0.0, PI, 0.0)
		gun.scale = Vector3.ONE * GUN_SCALE
		gun.visible = false
		_holder.add_child(gun)
		_guns.append(gun)
	_holder.visible = false
	_overlay.visible = false
	_touch.visible = Game.is_mobile or DisplayServer.is_touchscreen_available()
	$Overlay/Touch/Fire.button_down.connect(fire_start)
	$Overlay/Touch/Fire.button_up.connect(fire_stop)
	$Overlay/Touch/Switch.pressed.connect(switch_weapon)
	$Overlay/Touch/Exit.pressed.connect(disable)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("fps_toggle"):
		toggle()
		get_viewport().set_input_as_handled()
		return
	if not active:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_yaw -= event.relative.x * MOUSE_SENSITIVITY
		_pitch = clampf(_pitch - event.relative.y * MOUSE_SENSITIVITY, -PITCH_LIMIT, PITCH_LIMIT)
	elif event is InputEventMouseButton and event.device == InputEvent.DEVICE_ID_EMULATION:
		# A touch turned into a click (e.g. on the aim joystick): the FIRE button fires on touch screens.
		return
	elif event.is_action_pressed("fire"):
		fire_start()
	elif event.is_action_released("fire"):
		fire_stop()
	elif event.is_action_pressed("switch_weapon"):
		switch_weapon()
		get_viewport().set_input_as_handled()


func toggle() -> void:
	if active:
		disable()
	else:
		enable()


func enable() -> void:
	var player := Game.player
	if active or player == null or player.is_dead or Game.is_driving():
		return
	active = true
	var camera := Game.camera
	# Start looking where the third-person camera was looking.
	var forward := -camera.global_transform.basis.z
	_yaw = atan2(-forward.x, -forward.z)
	_pitch = 0.0
	camera.follow = false
	player.fps_controlled = true
	player.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_show_weapon(_weapon)
	_holder.visible = true
	_overlay.visible = true
	Game.fps_mode_changed.emit(true)


func disable() -> void:
	if not active:
		return
	active = false
	_trigger_held = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	var player := Game.player
	player.fps_controlled = false
	player.visible = not Game.is_driving() and not player.is_dead
	player.model.rotation.y = _yaw + PI
	var camera := Game.camera
	camera.yaw = _yaw
	camera.follow = true
	_holder.visible = false
	_overlay.visible = false
	Game.fps_mode_changed.emit(false)


func fire_start() -> void:
	if not active:
		return
	_trigger_held = true
	if not WEAPONS[_weapon].automatic:
		_try_shoot()


func fire_stop() -> void:
	_trigger_held = false


## Starts swapping to the next weapon.
func switch_weapon() -> void:
	if not active or _switch_phase != "":
		return
	_switch_sound.play()
	_pending_weapon = (_weapon + 1) % WEAPONS.size()
	_switch_phase = "lowering"
	_switch_timer = 0.0


func _physics_process(delta: float) -> void:
	if not active:
		return
	var player := Game.player
	if player.is_dead or Game.is_driving():
		disable()
		return
	if _trigger_held and WEAPONS[_weapon].automatic:
		_try_shoot()

	# Movement relative to where you look.
	var input := Input.get_vector("left", "right", "up", "down")
	var forward := Vector3(-sin(_yaw), 0.0, -cos(_yaw))
	var right := Vector3(cos(_yaw), 0.0, -sin(_yaw))
	var move := (right * input.x - forward * input.y).limit_length(1.0) * MOVE_SPEED
	player.velocity.x = move.x
	player.velocity.z = move.z
	if player.is_on_floor():
		player.velocity.y = JUMP_SPEED if Input.is_action_pressed("jump") else 0.0
	else:
		player.velocity.y -= GRAVITY * delta
	player.move_and_slide()

	_cooldown = maxf(0.0, _cooldown - delta)
	_recoil = maxf(0.0, _recoil - delta)
	_hit_marker = maxf(0.0, _hit_marker - delta)
	_flash = maxf(0.0, _flash - delta)


func _process(delta: float) -> void:
	if not active:
		return
	_yaw -= look_axis.x * STICK_YAW_SPEED * delta
	_pitch = clampf(_pitch - look_axis.y * STICK_PITCH_SPEED * delta, -PITCH_LIMIT, PITCH_LIMIT)
	var camera := Game.camera
	camera.global_position = Game.player.global_position + Vector3.UP * EYE_HEIGHT
	camera.rotation = Vector3(_pitch, _yaw, 0.0)
	_holder.global_transform = camera.global_transform
	_update_switch(delta)
	var gun := _guns[_weapon]
	gun.position = GUN_OFFSET + Vector3(0.0, _switch_offset, 0.05 if _recoil > 0.0 else 0.0)
	_muzzle.visible = _flash > 0.0
	_hit.visible = _hit_marker > 0.0


func _update_switch(delta: float) -> void:
	if _switch_phase == "":
		return
	_switch_timer += delta
	var t := minf(_switch_timer / SWITCH_HALF, 1.0)
	if _switch_phase == "lowering":
		_switch_offset = -0.25 * t
		if t >= 1.0:
			_weapon = _pending_weapon
			_show_weapon(_weapon)
			_switch_phase = "raising"
			_switch_timer = 0.0
	else:
		_switch_offset = -0.25 * (1.0 - t)
		if t >= 1.0:
			_switch_offset = 0.0
			_switch_phase = ""


func _show_weapon(index: int) -> void:
	for i in _guns.size():
		_guns[i].visible = i == index
	var config: Dictionary = WEAPONS[index]
	_crosshair.texture = config.crosshair
	_weapon_name.text = config.name
	_shoot_sound.stream = config.sound


func _try_shoot() -> void:
	if _cooldown > 0.0 or _switch_phase != "":
		return
	var config: Dictionary = WEAPONS[_weapon]
	_cooldown = config.cooldown
	_recoil = config.cooldown * 0.4
	_flash = 0.05
	_shoot_sound.play()
	_pitch = clampf(_pitch + config.kick, -PITCH_LIMIT, PITCH_LIMIT)

	var camera := Game.camera
	var origin := camera.global_position
	var spread: float = config.spread
	var direction := (-camera.global_transform.basis.z + Vector3(
		randf_range(-0.5, 0.5) * spread, randf_range(-0.5, 0.5) * spread, randf_range(-0.5, 0.5) * spread)).normalized()

	# Angels first, then civilians: a shot hits one if it passes close enough to its centre.
	for group in [["angels", ANGEL_HIT_RADIUS], ["npcs", NPC_HIT_RADIUS]]:
		for target in get_tree().get_nodes_in_group(group[0]):
			if target.is_dead or not target.is_in_group("hittable"):
				continue
			var centre: Vector3 = target.global_position + (Vector3.ZERO if group[0] == "angels" else Vector3.UP * 1.2)
			var along := (centre - origin).dot(direction)
			if along < 0.0 or along > config.range:
				continue
			var closest := origin + direction * along
			if closest.distance_to(centre) < group[1]:
				_hit_marker = 0.18
				target.take_hit(config.damage, direction)
				_spawn_impact(closest)
				return

	var query := PhysicsRayQueryParameters3D.create(origin, origin + direction * config.range)
	query.exclude = [Game.player.get_rid()]
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		_spawn_impact(hit.position + hit.normal * 0.05)


func _spawn_impact(point: Vector3) -> void:
	var spark := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.08
	sphere.height = 0.16
	spark.mesh = sphere
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color("ffff88")
	spark.material_override = material
	spark.position = point
	get_tree().current_scene.add_child(spark)
	get_tree().create_timer(0.1).timeout.connect(spark.queue_free)
