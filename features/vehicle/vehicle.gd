# *************************************************
# godot3-Cars-vs-Aliens-game by INhumanity_arts
# Released under MIT License
# *************************************************
# Vehicle: the Dodge Charger
#
# Port of the web version's src/Vehicle/Vehicle.ts onto Godot's VehicleBody3D:
# (1) drives only while the player is in it (`is_driving`)
# (2) accelerate / reverse / smoothed steering / brake
# (3) flight mode: gravity off, lift, thrust, yaw and pitch, then land
# (4) engine sound pitched by speed
# (5) spawn point and respawn, used by the game-over screen
# *************************************************

extends VehicleBody3D

class_name CarClass

enum {DRIVING, FLYING}

# ── Driving (Vehicle.ts: maxForce, maxSteerVal, steerSpeed, brakeForce) ──────
@export var max_rpm: int = 500
@export var max_torque: int = 200
## Widest steering angle in radians; the wheel turns toward it at `steer_speed`.
@export var max_steer: float = 0.6
@export var steer_speed: float = 5.0
@export var brake_force: float = 5.0
## Share of brake_force applied while nobody drives the car.
@export var parking_brake: float = 0.5

# ── Flight (Vehicle.ts: thrust, lift, turn; forces there were for a 5 000 kg car,
#    here they are accelerations so they hold for any mass) ─────────────────────
## Upward acceleration while Fly is held (m/s²).
@export var lift_accel: float = 2.5
## Forward acceleration while accelerating in the air (m/s²).
@export var thrust_accel: float = 2.5
## Angular velocity added per physics step for yaw and pitch (rad/s).
@export var turn_step: float = 0.005

## Whether the player starts in the car. The player feature turns this off.
@export var start_driving: bool = true
## Below this height the car counts as fallen off the map.
@export var void_height: float = -15.0

# Legacy fields the Godot 3 port's GameManager read.
@export var speed: float = 80.0
@export var FallingBelowMap: bool = false

var state := DRIVING
var spawn_transform: Transform3D

## True while the player is in the car; setting it emits Game.vehicle_entered / vehicle_exited.
var is_driving: bool = false:
	set(value):
		if is_driving == value:
			return
		is_driving = value
		if is_driving:
			Game.vehicle_entered.emit()
		else:
			_reset_controls()
			Game.vehicle_exited.emit()

@onready var backwheel1 : VehicleWheel3D = $backwheel1
@onready var backwheel2 : VehicleWheel3D = $backwheel2
@onready var carAudio : AudioStreamPlayer3D = $AudioStreamPlayer3D
@onready var carCamera : Camera3D = $Camera3D

var _current_steer := 0.0


func _ready() -> void:
	Game.vehicle = self
	spawn_transform = global_transform
	is_driving = start_driving
	if carAudio.stream:
		carAudio.stream.loop = true


func _physics_process(delta: float) -> void:
	FallingBelowMap = global_position.y < void_height
	_update_engine_audio()
	if not is_driving:
		# Parking brake: an empty car does not roll away.
		brake = brake_force * parking_brake
		return

	if Input.is_action_just_pressed("fly") or Input.is_action_pressed("fly"):
		_set_flying(true)
		apply_central_force(Vector3.UP * lift_accel * mass)
	if Input.is_action_just_pressed("land"):
		_set_flying(false)

	match state:
		DRIVING:
			_drive(delta)
		FLYING:
			_fly()


func _drive(delta: float) -> void:
	brake = 0.0
	# Steering eases toward its target, as Vehicle.ts' currentSteer does.
	var target := Input.get_axis("right", "left") * max_steer
	_current_steer += (target - _current_steer) * minf(1.0, steer_speed * delta)
	steering = _current_steer

	var acceleration := Input.get_axis("down", "up")
	for wheel in [backwheel1, backwheel2]:
		var rpm: float = wheel.get_rpm()
		# Mechanical drag: less force as the wheel nears max_rpm.
		wheel.engine_force = acceleration * max_torque * (1.0 - rpm / max_rpm)

	brake = brake_force if Input.is_action_pressed("brake") else 0.0


func _fly() -> void:
	# THRUST forward; YEW_LEFT / YEW_RIGHT turn; YEW_UP pitches the nose up.
	if Input.is_action_pressed("up"):
		apply_central_force(global_transform.basis.z * thrust_accel * mass)
	if Input.is_action_pressed("left"):
		angular_velocity.y += turn_step
	if Input.is_action_pressed("right"):
		angular_velocity.y -= turn_step
	if Input.is_action_pressed("down"):
		angular_velocity += global_transform.basis.x * -turn_step


## Turns gravity off and switches to flight controls (Vehicle.ts' toggleGravity(false) + LIFT).
func fly() -> void:
	if is_driving:
		_set_flying(true)
		apply_central_impulse(Vector3.UP * lift_accel * mass * 0.25)


## Turns gravity back on (Vehicle.ts' toggleGravity(true)).
func land() -> void:
	_set_flying(false)


func is_flying() -> bool:
	return state == FLYING


func _set_flying(on: bool) -> void:
	state = FLYING if on else DRIVING
	gravity_scale = 0.0 if on else 1.0
	if on:
		_reset_wheels()


func _reset_controls() -> void:
	_set_flying(false)
	_reset_wheels()
	brake = 0.0


func _reset_wheels() -> void:
	steering = 0.0
	_current_steer = 0.0
	for wheel in [backwheel1, backwheel2]:
		wheel.engine_force = 0.0


func _update_engine_audio() -> void:
	if carAudio.stream == null:
		return
	var moving := is_driving and linear_velocity.length() > 0.5
	if moving and not carAudio.playing:
		carAudio.play()
	elif not moving and carAudio.playing:
		carAudio.stop()
	carAudio.pitch_scale = clampf(0.7 + linear_velocity.length() / 30.0, 0.7, 2.0)


## Puts the car back at its spawn point, at rest (used by the game-over flow).
func respawn() -> void:
	_reset_controls()
	global_transform = spawn_transform
	linear_velocity = Vector3.ZERO
	angular_velocity = Vector3.ZERO


# Legacy hooks from the Godot 3 port.
func impact():
	print_debug("Impact")

func isFallingBelowMap() -> bool:
	return FallingBelowMap

func UpdateScore(scoreToAdd : int) -> void:
	Game.add_cash(scoreToAdd)

func _on_VehicleBody_body_entered(body):
	pass
