extends Camera3D
## Third-person orbit camera around the player or the car.
##
## Port of the web version's src/Camera/CameraController.ts: the camera sits on a
## sphere of radius `distance` around the target, at angles `yaw` and `pitch`, and
## looks at it. Yaw/pitch come from J L / I K, a right-mouse drag, or the right
## on-screen joystick (`joystick_axis`, set by the touch controls).
##
## While driving, the camera also eases back behind the car once manual input
## stops (`auto_align_when_driving`), as the Godot 3 port's chase camera did.

@export var distance := 7.0
@export var yaw := PI                   ## start behind the target
@export var pitch := 0.35               ## ~20° looking down
@export var yaw_speed := 2.0            ## rad/s at full key / stick input
@export var pitch_speed := 1.5
@export var pitch_min := 0.05
@export var pitch_max := 1.3
@export var mouse_sensitivity := 0.004  ## rad per pixel of right-mouse drag
## Height above the target's origin to look at (the car and the player have their origin at the bottom).
@export var target_height := 1.0

@export_group("Chase")
@export var auto_align_when_driving := true
## Seconds without manual camera input before it swings back behind the car.
@export var auto_align_delay := 1.5
@export var auto_align_speed := 2.0

## Right on-screen joystick, x and y in [-1, 1] (set by the touch controls).
var joystick_axis := Vector2.ZERO
## When false the camera is left alone (first-person mode or the death camera drive it).
var follow := true

var _mouse_delta := Vector2.ZERO
var _right_held := false
var _idle_time := 0.0


func _ready() -> void:
	Game.camera = self
	make_current()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		_right_held = event.pressed
	elif event is InputEventMouseMotion and _right_held \
			and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		_mouse_delta += event.relative


func _process(delta: float) -> void:
	if not follow:
		_mouse_delta = Vector2.ZERO
		return

	var key_yaw := Input.get_axis("cam_left", "cam_right") + joystick_axis.x
	var key_pitch := Input.get_axis("cam_up", "cam_down") + joystick_axis.y
	var manual := absf(key_yaw) > 0.01 or absf(key_pitch) > 0.01 or _mouse_delta != Vector2.ZERO

	yaw += key_yaw * yaw_speed * delta - _mouse_delta.x * mouse_sensitivity
	pitch = clampf(pitch + key_pitch * pitch_speed * delta + _mouse_delta.y * mouse_sensitivity,
			pitch_min, pitch_max)
	_mouse_delta = Vector2.ZERO

	_idle_time = 0.0 if manual else _idle_time + delta
	if auto_align_when_driving and Game.is_driving() and _idle_time > auto_align_delay:
		# Behind the car: opposite its forward (+Z) axis.
		var forward: Vector3 = Game.vehicle.global_transform.basis.z
		var behind_yaw := atan2(-forward.x, -forward.z)
		yaw = lerp_angle(yaw, behind_yaw, minf(1.0, auto_align_speed * delta))

	look_at_target(Game.focus_position())


## Places the camera on its orbit around `target` and points it there.
func look_at_target(target: Vector3) -> void:
	var aim := target + Vector3.UP * target_height
	var offset := Vector3(sin(yaw) * cos(pitch), sin(pitch), cos(yaw) * cos(pitch)) * distance
	global_position = aim + offset
	look_at(aim, Vector3.UP)
