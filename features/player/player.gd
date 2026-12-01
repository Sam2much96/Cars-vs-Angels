extends CharacterBody3D
## The player on foot: walks, gets in and out of the car, kicks, dies as a ragdoll.
##
## Port of the web version's src/Characters/Human.ts.
## - Moves relative to the camera with W A S D / the left joystick and faces where it walks.
## - E gets in the car when close enough, and out again beside it.
## - X plays the flying kick; anything in the `hittable` group in front of the
##   player when the kick lands takes damage (Human.ts' hand and foot hitboxes).
## - die() turns the body into a ragdoll (Human.ts' cannon-es ragdoll, here with
##   Godot's PhysicalBoneSimulator3D on the same eleven bones); respawn() undoes it.

signal died

const ANIM_WALK := "walking"
const ANIM_IDLE := "idle_breathe"
const ANIM_KICK := "flying_kick"
## Physics layer 3, used by the ragdoll's bodies only.
const RAGDOLL_LAYER := 1 << 2

## Ragdoll bodies: bone -> the bone its capsule reaches to (Human.ts' RAGDOLL_BONE_MAP).
const RAGDOLL_BONES := {
	"pelvis": "spine_01",
	"spine_03": "neck_01",
	"head": "",
	"upperarm_l": "lowerarm_l",
	"lowerarm_l": "hand_l",
	"upperarm_r": "lowerarm_r",
	"lowerarm_r": "hand_r",
	"thigh_l": "calf_l",
	"calf_l": "foot_l",
	"thigh_r": "calf_r",
	"calf_r": "foot_r",
}

@export var move_speed := 8.0
@export var gravity := 20.0
## How close to the car (metres from its centre) the player must be to get in.
@export var enter_distance := 8.0
## Where the player stands after getting out, in the car's local space (its left side).
@export var exit_offset := Vector3(3.5, 0.5, 0.0)
@export var kick_damage := 15
@export var kick_range := 3.0
## Seconds into the kick when the hit lands.
@export var kick_hit_time := 0.45

## Joystick input from the touch controls, x right / y down in [-1, 1].
var joystick_axis := Vector2.ZERO
## When true, first-person mode moves the body and this script only animates it.
var fps_controlled := false
var is_dead := false
var spawn_point: Vector3

var _anim: AnimationPlayer
var _skeleton: Skeleton3D
var _ragdoll: PhysicalBoneSimulator3D
var _kick_timer := -1.0
var _kick_hit_done := false

@onready var model: Node3D = $Model
@onready var footsteps: AudioStreamPlayer3D = $Footsteps
@onready var collision: CollisionShape3D = $CollisionShape3D


func _ready() -> void:
	Game.player = self
	spawn_point = global_position
	_anim = model.find_children("*", "AnimationPlayer", true, false)[0]
	_skeleton = model.find_children("*", "Skeleton3D", true, false)[0]
	_prepare_animations()
	_build_ragdoll()
	_play(ANIM_IDLE)
	Game.vehicle_entered.connect(_on_vehicle_entered)
	Game.vehicle_exited.connect(_on_vehicle_exited)
	if Game.is_driving():
		_on_vehicle_entered()


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	if Game.is_driving():
		# Ride along, hidden, so systems that ask for the player's position still get one.
		global_position = Game.vehicle.global_position
		if Input.is_action_just_pressed("interact"):
			exit_vehicle()
		return
	if fps_controlled:
		return

	if Input.is_action_just_pressed("interact"):
		if enter_vehicle():
			return
	if Input.is_action_just_pressed("attack") and _kick_timer < 0.0:
		_start_kick()

	var input := Input.get_vector("left", "right", "up", "down") + joystick_axis
	input = input.limit_length(1.0)
	var direction := Vector3.ZERO
	if input.length() > 0.05 and Game.camera:
		# Camera-relative, flattened onto the ground (Human.ts STATE_WALKING).
		var basis := Game.camera.global_transform.basis
		var forward := Vector3(-basis.z.x, 0.0, -basis.z.z).normalized()
		var right := Vector3(basis.x.x, 0.0, basis.x.z).normalized()
		direction = (right * input.x - forward * input.y).normalized()

	velocity.x = direction.x * move_speed
	velocity.z = direction.z * move_speed
	velocity.y = 0.0 if is_on_floor() else velocity.y - gravity * delta
	move_and_slide()

	if direction != Vector3.ZERO:
		model.rotation.y = atan2(direction.x, direction.z)
	_update_kick(delta)
	if _kick_timer < 0.0:
		_play(ANIM_WALK if direction != Vector3.ZERO else ANIM_IDLE)
	_set_footsteps(direction != Vector3.ZERO and is_on_floor())


# ── Vehicle ──────────────────────────────────────────────────────────────────

## Gets in the car if it is close enough. Returns whether the player got in.
func enter_vehicle() -> bool:
	var car := Game.vehicle
	if car == null or is_dead or global_position.distance_to(car.global_position) > enter_distance:
		return false
	car.is_driving = true
	return true


func exit_vehicle() -> void:
	var car := Game.vehicle
	if car == null:
		return
	car.is_driving = false


func _on_vehicle_entered() -> void:
	visible = false
	collision.disabled = true
	_set_footsteps(false)
	_kick_timer = -1.0


func _on_vehicle_exited() -> void:
	var car := Game.vehicle
	global_position = car.global_transform * exit_offset
	velocity = Vector3.ZERO
	model.rotation.y = car.rotation.y
	collision.disabled = false
	visible = not fps_controlled
	_play(ANIM_IDLE)


## Interact (E or the Enter button): get in the car when on foot, out when driving.
func interact() -> void:
	if Game.is_driving():
		exit_vehicle()
	else:
		enter_vehicle()


# ── Attack ───────────────────────────────────────────────────────────────────

## Starts the flying kick (X or the attack button).
func attack() -> void:
	if not is_dead and not Game.is_driving() and _kick_timer < 0.0:
		_start_kick()


func _start_kick() -> void:
	_kick_timer = 0.0
	_kick_hit_done = false
	_play(ANIM_KICK, 0.1)


func _update_kick(delta: float) -> void:
	if _kick_timer < 0.0:
		return
	_kick_timer += delta
	if not _kick_hit_done and _kick_timer >= kick_hit_time:
		_kick_hit_done = true
		_land_kick()
	if _kick_timer >= _anim.get_animation(ANIM_KICK).length:
		_kick_timer = -1.0


func _land_kick() -> void:
	var facing := Vector3(sin(model.rotation.y), 0.0, cos(model.rotation.y))
	for target in get_tree().get_nodes_in_group("hittable"):
		if not (target is Node3D) or not target.has_method("take_hit"):
			continue
		var to_target: Vector3 = target.global_position - global_position
		to_target.y = 0.0
		if to_target.length() <= kick_range and facing.dot(to_target.normalized()) > 0.3:
			target.take_hit(kick_damage, facing)


# ── Health and ragdoll ───────────────────────────────────────────────────────

## Turns the player into a ragdoll. `impulse` pushes the body as it falls.
func die(impulse := Vector3.ZERO) -> void:
	if is_dead:
		return
	is_dead = true
	_kick_timer = -1.0
	_set_footsteps(false)
	_anim.stop()
	collision.disabled = true
	velocity = Vector3.ZERO
	_ragdoll.active = true
	# Put every body on its bone first, so the joints start from the current pose.
	for body in _ragdoll.get_children():
		if body is PhysicalBone3D:
			var pose := _skeleton.get_bone_global_pose(_skeleton.find_bone(body.bone_name))
			body.global_transform = _skeleton.global_transform * pose * body.body_offset
	_ragdoll.physical_bones_start_simulation()
	if impulse != Vector3.ZERO:
		for body in _ragdoll.get_children():
			if body is PhysicalBone3D:
				body.apply_central_impulse(impulse)
	died.emit()


## Stands the player back up at its spawn point.
func respawn() -> void:
	_ragdoll.physical_bones_stop_simulation()
	_ragdoll.active = false
	_skeleton.reset_bone_poses()
	is_dead = false
	global_position = spawn_point
	velocity = Vector3.ZERO
	collision.disabled = Game.is_driving()
	visible = not Game.is_driving() and not fps_controlled
	_play(ANIM_IDLE, 0.0)


## World position of the ragdoll's pelvis while dead, otherwise the player's position.
func body_position() -> Vector3:
	if is_dead:
		var pelvis := _skeleton.find_bone("pelvis")
		return _skeleton.global_transform * _skeleton.get_bone_global_pose(pelvis).origin
	return global_position


func _build_ragdoll() -> void:
	_ragdoll = PhysicalBoneSimulator3D.new()
	_ragdoll.name = "Ragdoll"
	_ragdoll.active = false
	_skeleton.add_child(_ragdoll)
	var model_scale := model.scale.x
	for bone_name in RAGDOLL_BONES:
		var bone := _skeleton.find_bone(bone_name)
		if bone < 0:
			push_warning("Player ragdoll: no bone %s" % bone_name)
			continue
		var rest := _skeleton.get_bone_global_rest(bone)
		var tip_name: String = RAGDOLL_BONES[bone_name]
		var length := 0.25
		if tip_name != "":
			length = rest.origin.distance_to(_skeleton.get_bone_global_rest(_skeleton.find_bone(tip_name)).origin)
		var radius := 0.13 if bone_name in ["pelvis", "spine_03", "head"] else 0.07

		var body := PhysicalBone3D.new()
		body.name = bone_name
		body.bone_name = bone_name
		body.mass = 5.0
		# Pin joints: cone joints built at runtime fed energy into the body and threw it
		# metres into the air; pins stay stable and the damping keeps the limbs from flailing.
		body.joint_type = PhysicalBone3D.JOINT_TYPE_PIN if bone_name != "pelvis" else PhysicalBone3D.JOINT_TYPE_NONE
		# Ragdoll parts collide with the world only (layer 1), not with each other:
		# the capsules overlap at the joints and would push the body apart.
		body.collision_layer = RAGDOLL_LAYER
		body.collision_mask = 1
		body.linear_damp = 0.5
		body.angular_damp = 4.0
		# The capsule runs along the bone (its local +Y), centred halfway to the next joint.
		body.body_offset = Transform3D(Basis(), Vector3(0.0, length * 0.5, 0.0))
		body.joint_offset = Transform3D(Basis(), Vector3(0.0, -length * 0.5, 0.0))
		var capsule := CapsuleShape3D.new()
		capsule.radius = radius * model_scale
		capsule.height = maxf(length * model_scale, capsule.radius * 2.0 + 0.01)
		var shape := CollisionShape3D.new()
		shape.shape = capsule
		body.add_child(shape)
		_ragdoll.add_child(body)


# ── Animation and sound ──────────────────────────────────────────────────────

func _prepare_animations() -> void:
	# The Mixamo clips move the hips: the idle sits 1.1 m off to the side and the
	# kick travels 2 m. Pin the pelvis' horizontal position to the walk cycle's so
	# every clip plays in place, and loop the walk and idle.
	var walk := _anim.get_animation(ANIM_WALK)
	var pelvis_path := NodePath(str(_anim.get_node(_anim.root_node).get_path_to(_skeleton)) + ":pelvis")
	var walk_track := walk.find_track(pelvis_path, Animation.TYPE_POSITION_3D)
	var anchor: Vector3 = walk.track_get_key_value(walk_track, 0) if walk_track >= 0 else Vector3.ZERO
	for anim_name in [ANIM_IDLE, ANIM_KICK]:
		var anim := _anim.get_animation(anim_name)
		var track := anim.find_track(pelvis_path, Animation.TYPE_POSITION_3D)
		if track < 0:
			continue
		for k in anim.track_get_key_count(track):
			var p: Vector3 = anim.track_get_key_value(track, k)
			anim.track_set_key_value(track, k, Vector3(anchor.x, anchor.y, p.z))
	walk.loop_mode = Animation.LOOP_LINEAR
	_anim.get_animation(ANIM_IDLE).loop_mode = Animation.LOOP_LINEAR


func _play(anim_name: String, blend := 0.2) -> void:
	if is_dead or _anim.current_animation == anim_name:
		return
	_anim.play(anim_name, blend)


func _set_footsteps(on: bool) -> void:
	if on and not footsteps.playing:
		footsteps.play()
	elif not on and footsteps.playing:
		footsteps.stop()
