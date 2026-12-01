extends CharacterBody3D
## A civilian who wanders the city and can be run over, kicked or shot.
##
## Port of the web version's src/Characters/NPC.ts:
## - picks a random walkable point in the city and follows a nav-grid path to it,
##   re-planning every few seconds;
## - a car hit above 3 m/s, a kick or a shot hurts it; at 0 health it tumbles away
##   (a rigid body launched with the car's speed), emits Game.npc_killed, and its
##   body is removed after a few seconds.

const MOVE_SPEED := 3.5
const WAYPOINT_REACH := 2.5
const REPATH_EVERY := 4.0
const DESPAWN_DELAY := 4.0
## The area civilians wander in (NPC.ts' CITY_MIN/MAX).
const CITY := Rect2(-140, -90, 230, 180)
## Physics layer 4: civilians and angels. The car does not collide with it, so it
## drives through people as the web version's 5 000 kg car does.
const CHARACTER_LAYER := 1 << 3

@export var max_hp := 100
## Civilians are held at this height instead of falling, as NPC.ts holds them at a
## fixed height: the ground has holes under the water they could otherwise fall into.
@export var ground_height := 0.0
## Alternative skin texture given to about half the civilians.
@export var light_skin: Texture2D

var id: String
var hp := 100
var is_dead := false

var _path: Array[Vector3] = []
var _repath_timer := 0.0
var _knockback := Vector3.ZERO
var _knockback_timer := 0.0
var _anim: AnimationPlayer

@onready var model: Node3D = $Model
@onready var _car_sensor: Area3D = $CarSensor

static var _next_id := 0


func _ready() -> void:
	id = "npc_%d" % _next_id
	_next_id += 1
	hp = max_hp
	collision_layer = CHARACTER_LAYER
	collision_mask = 1
	add_to_group("hittable")
	add_to_group("npcs")
	_anim = model.find_children("*", "AnimationPlayer", true, false)[0]
	CJModel.prepare_animations(_anim, model.find_children("*", "Skeleton3D", true, false)[0])
	_anim.play("walking")
	_anim.seek(randf() * _anim.current_animation_length)
	_car_sensor.body_entered.connect(_on_car_sensor_body_entered)
	_dress()
	_repath_timer = randf() * REPATH_EVERY


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	velocity.y = (ground_height - global_position.y) * 4.0

	if _knockback_timer > 0.0:
		_knockback_timer -= delta
		velocity.x = _knockback.x
		velocity.z = _knockback.z
		move_and_slide()
		return

	_repath_timer -= delta
	if _repath_timer <= 0.0 or _path.is_empty():
		_repath_timer = REPATH_EVERY
		if Game.nav_grid:
			var target: Vector3 = Game.nav_grid.random_walkable_point(CITY, global_position.y)
			_path = Game.nav_grid.find_path(global_position, target)

	var moving := false
	if not _path.is_empty():
		var to_wp := _path[0] - global_position
		to_wp.y = 0.0
		if to_wp.length() < WAYPOINT_REACH:
			_path.pop_front()
		else:
			var dir := to_wp.normalized()
			velocity.x = dir.x * MOVE_SPEED
			velocity.z = dir.z * MOVE_SPEED
			model.rotation.y = atan2(dir.x, dir.z)
			moving = true
	if not moving:
		velocity.x = 0.0
		velocity.z = 0.0
	move_and_slide()
	var anim_name := "walking" if moving else "idle_breathe"
	if _anim.current_animation != anim_name:
		_anim.play(anim_name, 0.2)


## Damage from a kick or a shot, pushing the civilian along `direction`.
func take_hit(damage: int, direction: Vector3) -> void:
	if is_dead:
		return
	hp -= damage
	if hp <= 0:
		die(direction * 12.0)
		return
	_push(direction * 5.0, 0.4)


func _on_car_sensor_body_entered(body: Node3D) -> void:
	if is_dead or body != Game.vehicle:
		return
	var car_velocity: Vector3 = Game.vehicle.linear_velocity
	var speed := car_velocity.length()
	if speed < 3.0:
		return
	hp -= mini(100, int(speed * 12.0))
	var direction := car_velocity / speed
	if hp <= 0:
		die(direction * speed)
	else:
		_push(direction * speed * 0.5, 0.6)


func _push(knockback: Vector3, seconds: float) -> void:
	_knockback = Vector3(knockback.x, 0.0, knockback.z)
	_knockback_timer = seconds


## Kills the civilian: its body tumbles off with `launch` velocity and is removed later.
func die(launch := Vector3.ZERO) -> void:
	if is_dead:
		return
	is_dead = true
	hp = 0
	remove_from_group("hittable")
	_anim.pause()
	Game.npc_killed.emit(id)

	# The body tumbles as one rigid piece, as NPC.ts' tumble sphere does.
	var tumble := RigidBody3D.new()
	tumble.mass = 70.0
	tumble.linear_damp = 0.25
	tumble.angular_damp = 0.3
	tumble.collision_layer = CHARACTER_LAYER
	tumble.collision_mask = 1
	var sphere := SphereShape3D.new()
	sphere.radius = 0.55
	var shape := CollisionShape3D.new()
	shape.shape = sphere
	tumble.add_child(shape)
	tumble.position = global_position + Vector3.UP * 0.9
	tumble.linear_velocity = Vector3(launch.x, 6.0, launch.z)
	tumble.angular_velocity = Vector3(randf_range(-5, 5), randf_range(-5, 5), randf_range(-5, 5))
	get_parent().add_child.call_deferred(tumble)
	model.reparent.call_deferred(tumble)
	# Deferred: die() can run inside a physics callback (the car sensor).
	$CollisionShape3D.set_deferred("disabled", true)
	_car_sensor.set_deferred("monitoring", false)
	get_tree().create_timer(DESPAWN_DELAY).timeout.connect(func():
		tumble.queue_free()
		queue_free())


## A random outfit colour, and a light or dark skin, so the crowd is not identical.
func _dress() -> void:
	# The suit texture is dark denim, which the tint multiplies, so keep tints bright.
	var outfit := Color.from_hsv(randf(), randf_range(0.5, 0.9), 1.0) * 1.6
	for mesh in model.find_children("*", "MeshInstance3D", true, false):
		for i in mesh.get_surface_override_material_count():
			var material := mesh.get_active_material(i) as BaseMaterial3D
			if material == null:
				continue
			if mesh.name.contains("casualsuit"):
				material = material.duplicate()
				material.albedo_color = outfit
				mesh.set_surface_override_material(i, material)
			elif mesh.name == "Human" and randf() < 0.5 and light_skin:
				material = material.duplicate()
				material.albedo_texture = light_skin
				mesh.set_surface_override_material(i, material)

