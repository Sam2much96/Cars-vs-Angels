extends Mission
## Purge the Angels: kill all five angels within ten minutes ($10 000).
## Port of src/Missions/KillAllAngelsMission.ts: one angel at each of the
## spawner's five points; the objective counts them down.

var _total := 0
var _remaining := 0


func _init() -> void:
	super("kill-all-angels", "Purge the Angels", 10000)
	time_limit = 600.0
	add_objective("Kill all Angels")


func _on_start() -> void:
	Game.angel_defeated.connect(_on_angel_defeated)
	_total = angel_spawner().spawn_wave().size()
	_remaining = _total
	set_objective_label(0, _label())


func _on_angel_defeated(_id: String) -> void:
	if not is_active():
		return
	_remaining = maxi(0, _remaining - 1)
	set_objective_label(0, _label())
	if _remaining == 0:
		complete_objective_at(0)


func _on_end() -> void:
	Game.angel_defeated.disconnect(_on_angel_defeated)
	angel_spawner().clear()


func _label() -> String:
	return "Kill all Angels (%d/%d)" % [_total - _remaining, _total]
