extends Node
## Game — the shared context, event bus and score store.
##
## Port of the web version's `src/core/context.ts` (the GameContext every system
## receives), `src/UI/ui-score.ts` (the cash/health store) and its `CustomEvent`
## bus (`vehicle-enter`, `game-over`, `angel-defeated`, ...), which become signals.
##
## Registered as the `Game` autoload, so any script can reach it as `Game`.

# ── Events (the web version's CustomEvents) ──────────────────────────────────
signal cash_changed(value: int)
signal health_changed(value: int)
signal vehicle_entered
signal vehicle_exited
signal game_over
signal game_over_reset
signal angel_defeated(id: String)
signal npc_killed(id: String)
signal load_progress(percent: int, label: String)
signal world_ready
signal fps_mode_changed(active: bool)

# ── Score store (ui-score.ts) ────────────────────────────────────────────────
const START_CASH := 0
const START_HEALTH := 75

var cash: int = START_CASH:
	set(value):
		cash = value
		cash_changed.emit(cash)

var health: int = START_HEALTH:
	set(value):
		health = value
		health_changed.emit(health)

# ── Shared references (GameContext). Systems register themselves when ready. ──
var player: Node3D
var vehicle: VehicleBody3D
var camera: Camera3D
var level: Node3D
var nav_grid: RefCounted
var angels: Array = []
var npcs: Array = []
## The player's items (features/inventory).
var inventory := Inventory.new()

## Mobile builds use cheaper settings (fewer particles, smaller minimap), as the web version does.
var is_mobile: bool = OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios")


func add_cash(amount: int) -> void:
	cash += amount


## True while the player is inside the car.
func is_driving() -> bool:
	return vehicle != null and vehicle.get("is_driving") == true


## Where the player currently is: the car while driving, otherwise the character.
func focus_position() -> Vector3:
	if is_driving():
		return vehicle.global_position
	if player != null:
		return player.global_position
	if vehicle != null:
		return vehicle.global_position
	return Vector3.ZERO


## Resets the score store to its starting values (used when a new game starts).
func reset_scores() -> void:
	cash = START_CASH
	health = START_HEALTH
