extends Mission
## A template: catch a target, or evade it for a while.
## Port of src/Missions/ChaseMission.ts (not used by the web game's missions).
## mode "chase": get within catch_radius of `target`. mode "evade": stay out of
## its reach for evade_duration seconds.

var target: Node3D
var mode := "chase"
var catch_radius := 6.0
var evade_duration := 60.0
var _evade_elapsed := 0.0


func _init(mission_id: String, mission_title: String, p_target: Node3D, p_mode := "chase",
		mission_reward := 750, p_time_limit := 90.0) -> void:
	super(mission_id, mission_title, mission_reward)
	target = p_target
	mode = p_mode
	time_limit = p_time_limit
	add_objective("Catch the target" if mode == "chase" else "Evade for %ds" % int(evade_duration))


func _on_start() -> void:
	_evade_elapsed = 0.0


func _update(delta: float) -> void:
	if not is_instance_valid(target):
		return
	var distance := Game.focus_position().distance_to(target.global_position)
	if mode == "chase":
		if distance < catch_radius:
			complete_objective_at(0)
		return
	if distance < catch_radius:
		fail("You were caught!")
		return
	_evade_elapsed += delta
	set_objective_label(0, "Evade for %ds" % ceili(maxf(0.0, evade_duration - _evade_elapsed)))
	if _evade_elapsed >= evade_duration:
		complete_objective_at(0)
