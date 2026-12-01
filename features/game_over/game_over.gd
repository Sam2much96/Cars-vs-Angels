extends CanvasLayer
## WASTED: dying and respawning.
##
## Port of the web version's triggerGameOver() in game.ts and src/UI/GameOver.tsx.
## When the car or the player falls below VOID_HEIGHT (or health runs out), the
## player is put back at the spawn point and collapses as a ragdoll there, the
## WASTED screen appears, and the camera slowly dollies toward the body. After
## RESPAWN_DELAY the car and the player respawn, health is restored and cash
## resets, and the screen fades away.

const VOID_HEIGHT := -15.0
const RESPAWN_DELAY := 3.0
const RESPAWN_HEALTH := 100

var active := false

@onready var _screen: Control = $Screen
@onready var _wasted: Label = $Screen/Box/Wasted


func _ready() -> void:
	_screen.hide()
	Game.health_changed.connect(_on_health_changed)


func _physics_process(_delta: float) -> void:
	if active:
		_update_death_camera()
		return
	var car_y: float = Game.vehicle.global_position.y if Game.vehicle else 0.0
	# While driving, the player rides inside the car, so only the car counts.
	var player_y: float = Game.player.global_position.y if Game.player and not Game.is_driving() else 0.0
	if car_y < VOID_HEIGHT or player_y < VOID_HEIGHT:
		trigger()


func _on_health_changed(value: int) -> void:
	if value <= 0 and not active:
		trigger()


## Starts the game-over sequence.
func trigger() -> void:
	if active:
		return
	active = true
	var player := Game.player
	var fps := get_tree().get_first_node_in_group("fps")
	if fps and fps.active:
		fps.disable()
	if Game.is_driving():
		Game.vehicle.is_driving = false
	# Collapse at the spawn point, so the body falls in view and not in the void.
	player.global_position = player.spawn_point
	player.velocity = Vector3.ZERO
	player.visible = true
	player.die()
	var camera := Game.camera
	camera.follow = false
	camera.global_position = player.spawn_point + Vector3(0, 5, -10)
	camera.look_at(player.spawn_point + Vector3.UP)
	if Game.health > 0:
		Game.health = 0
	Game.game_over.emit()
	_show()
	get_tree().create_timer(RESPAWN_DELAY, false).timeout.connect(_respawn)


func _update_death_camera() -> void:
	var camera := Game.camera
	var body: Vector3 = Game.player.body_position()
	camera.global_position = camera.global_position.lerp(body + Vector3(0, 2.5, -5), 0.04)
	camera.look_at(body + Vector3.UP * 0.5)


func _respawn() -> void:
	if Game.vehicle:
		Game.vehicle.respawn()
	Game.player.respawn()
	Game.health = RESPAWN_HEALTH
	Game.cash = 0
	Game.camera.follow = true
	active = false
	Game.game_over_reset.emit()
	_hide()


func _show() -> void:
	_screen.show()
	_screen.modulate.a = 1.0
	# WASTED lands from 2.5× size.
	_wasted.pivot_offset = _wasted.size * 0.5
	_wasted.scale = Vector2(2.5, 2.5)
	_wasted.modulate.a = 0.0
	var tween := create_tween().set_parallel()
	tween.tween_property(_wasted, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	tween.tween_property(_wasted, "modulate:a", 1.0, 0.4)


func _hide() -> void:
	var tween := create_tween()
	tween.tween_property(_screen, "modulate:a", 0.0, 0.8)
	tween.tween_callback(_screen.hide)
