extends Mission
## A template: destroy a list of targets.
## Port of src/Missions/DestroyMission.ts (not used by the web game's missions).
## Each target is {"node": Node3D, "health": int, "label": String}; damage_target()
## lowers its health, and at 0 it is hidden and its objective done.

var targets: Array[Dictionary] = []


func _init(mission_id: String, mission_title: String, p_targets: Array[Dictionary],
		mission_reward := 1000, p_time_limit := 180.0) -> void:
	super(mission_id, mission_title, mission_reward)
	targets = p_targets
	time_limit = p_time_limit
	for target in targets:
		target["destroyed"] = false
		add_objective("Destroy " + str(target.label))


func _update(_delta: float) -> void:
	for i in targets.size():
		var target := targets[i]
		if not target.destroyed and target.health <= 0:
			target.destroyed = true
			complete_objective_at(i)
			if is_instance_valid(target.node):
				target.node.visible = false


func damage_target(index: int, amount: int) -> void:
	if index >= 0 and index < targets.size() and not targets[index].destroyed:
		targets[index].health = maxi(0, targets[index].health - amount)
