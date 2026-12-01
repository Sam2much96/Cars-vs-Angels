extends Mission
## Eliminate Targets: kill three civilians within three minutes ($5 000).
## Port of src/Missions/KillNPCsMission.ts. While it runs, civilians show on the minimap.

const TARGET := 3

var _kills := 0


func _init() -> void:
	super("kill-npcs", "Eliminate Targets", 5000)
	time_limit = 180.0
	add_objective(_label())


func _on_start() -> void:
	_kills = 0
	set_objective_label(0, _label())
	Game.npc_killed.connect(_on_npc_killed)


func _on_npc_killed(_id: String) -> void:
	if not is_active():
		return
	_kills = mini(TARGET, _kills + 1)
	set_objective_label(0, _label())
	if _kills >= TARGET:
		complete_objective_at(0)


func _on_end() -> void:
	Game.npc_killed.disconnect(_on_npc_killed)


func _label() -> String:
	return "Eliminate civilians (%d/%d)" % [_kills, TARGET]
