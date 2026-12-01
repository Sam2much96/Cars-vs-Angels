extends CharacterBody3D
## An angel: floats, glows, hunts the player, and bursts into light when killed.
##
## Port of the web version's src/Characters/Enemy.ts:
## - floats at FLOAT_HEIGHT with a pulsing yellow light and a yellow glow on its materials;
## - follows the player (or the car while driving) along nav-grid paths, re-planning
##   every 1.5 s, and stops FOLLOW_DIST away;
## - the car rams it above 3 m/s for speed × 10 damage; kicks and shots damage it and
##   knock it back; touching the player shoves them away and costs 5 health;
## - at 0 health it plays the death effect and emits Game.angel_defeated(id).

const FOLLOW_DIST := 7.0
const MOVE_SPEED := 6.0
const REPATH_INTERVAL := 1.5
const FLOAT_HEIGHT := 4.0
const WAYPOINT_REACH := 3.0
const VOID_HEIGHT := -15.0
const GLOW := Color("ffe060")
## Physics layer 4, shared with the civilians: the car does not collide with it.
const CHARACTER_LAYER := 1 << 3

@export var max_health := 100
@export var touch_damage := 5
@export var death_fx: PackedScene

var id := "angel-0"
var health := 100
var is_dead := false

var _path: Array[Vector3] = []
var _repath_timer := 0.0
var _knockback := Vector3.ZERO
var _knockback_timer := 0.0
var _touch_cooldown := 0.0
var _time := 0.0

@onready var model: Node3D = $Model
@onready var glow_light: OmniLight3D = $Glow
@onready var _sensor: Area3D = $Sensor


func _ready() -> void:
	health = max_health
	collision_layer = CHARACTER_LAYER
	collision_mask = 1
	add_to_group("hittable")
	add_to_group("angels")
	_sensor.body_entered.connect(_on_sensor_body_entered)
	_add_glow()
	var anim: AnimationPlayer = model.find_children("*", "AnimationPlayer", true, false)[0]
	var clip := anim.get_animation_list()[0]
	anim.get_animation(clip).loop_mode = Animation.LOOP_LINEAR
	anim.play(clip)


func _physics_process(delta: float) -> void:
	if is_dead:
		return
	_time += delta
	glow_light.light_energy = 1.5 + sin(_time * 3.0) * 0.6
	_touch_cooldown = maxf(0.0, _touch_cooldown - delta)
	if global_position.y < VOID_HEIGHT:
		die()
		return

	var target := Game.focus_position()
	var to_target := target - global_position
	to_target.y = 0.0
	var distance := to_target.length()

	_knockback_timer = maxf(0.0, _knockback_timer - delta)
	var horizontal := Vector3.ZERO
	if _knockback_timer > 0.0:
		horizontal = _knockback
	elif distance > FOLLOW_DIST:
		_repath_timer -= delta
		if (_repath_timer <= 0.0 or _path.is_empty()) and Game.nav_grid:
			_repath_timer = REPATH_INTERVAL
			_path = Game.nav_grid.find_path(global_position, target)
		if not _path.is_empty():
			var to_wp := _path[0] - global_position
			to_wp.y = 0.0
			if to_wp.length() < WAYPOINT_REACH:
				_path.pop_front()
			if not _path.is_empty():
				var dir := (_path[0] - global_position)
				dir.y = 0.0
				if dir.length() > 0.1:
					horizontal = dir.normalized() * MOVE_SPEED
					model.rotation.y = atan2(dir.x, dir.z)
	elif distance > 0.1:
		model.rotation.y = atan2(to_target.x, to_target.z)

	velocity = Vector3(horizontal.x, (FLOAT_HEIGHT - global_position.y) * 5.0, horizontal.z)
	move_and_slide()
	_check_player_touch()


## Damage from a kick or a shot (Enemy.ts' angel-hit), knocking it back along `direction`.
func take_hit(damage: int, direction: Vector3) -> void:
	if is_dead:
		return
	health -= damage
	if health <= 0:
		die()
		return
	_knock(direction * 30.0 / 10.0, 0.5)


func _on_sensor_body_entered(body: Node3D) -> void:
	if is_dead or body != Game.vehicle:
		return
	var car_velocity: Vector3 = Game.vehicle.linear_velocity
	var speed := car_velocity.length()
	if speed <= 3.0:
		return
	health -= mini(100, int(speed * 10.0))
	if health <= 0:
		die()
	else:
		_knock(car_velocity * 0.5, 1.0)


func _check_player_touch() -> void:
	var player := Game.player
	if player == null or Game.is_driving() or player.is_dead or _touch_cooldown > 0.0:
		return
	var offset: Vector3 = player.global_position - global_position
	var flat := Vector2(offset.x, offset.z)
	if flat.length() < 2.5 and absf(offset.y + 1.5) < 3.0:
		_touch_cooldown = 1.0
		var away := Vector3(flat.x, 0.0, flat.y).normalized() if flat.length() > 0.01 else Vector3.FORWARD
		player.push(away * 9.0 + Vector3.UP * 4.0)
		Game.health -= touch_damage


func _knock(knockback: Vector3, seconds: float) -> void:
	_knockback = Vector3(knockback.x, 0.0, knockback.z)
	_knockback_timer = seconds
	_path.clear()
	_repath_timer = 0.0


## Kills the angel with its burst of light (AngelDeathFX) and Game.angel_defeated.
func die() -> void:
	if is_dead:
		return
	is_dead = true
	health = 0
	Game.angel_defeated.emit(id)
	if death_fx:
		var fx: Node3D = death_fx.instantiate()
		# Positioned before entering the tree: the sparks start emitting in _ready.
		fx.position = get_parent().to_local(global_position)
		get_parent().add_child(fx)
	_remove()


## Removes the angel without the effect or the event (mission cleanup).
func silent_remove() -> void:
	if is_dead:
		return
	is_dead = true
	health = 0
	_remove()


func _remove() -> void:
	remove_from_group("hittable")
	Game.angels.erase(self)
	queue_free()


func _add_glow() -> void:
	# Enemy.ts: emissive 0xffe060 at 0.6 on every material.
	for mesh in model.find_children("*", "MeshInstance3D", true, false):
		for i in mesh.mesh.get_surface_count():
			var material := mesh.get_active_material(i) as BaseMaterial3D
			if material == null:
				continue
			material = material.duplicate()
			material.emission_enabled = true
			material.emission = GLOW
			material.emission_energy_multiplier = 0.6
			mesh.set_surface_override_material(i, material)
