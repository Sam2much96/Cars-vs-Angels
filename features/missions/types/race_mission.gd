extends Mission
## A template: drive through checkpoints in order to the finish line.
## Port of src/Missions/RaceMission.ts (not used by the web game's missions):
## one marker shows at a time (yellow, the last one red), each reached within 6 m.

var checkpoints: Array[Vector3] = []
var _current := 0
var _markers: Array[MissionMarker] = []


func _init(mission_id: String, mission_title: String, p_checkpoints: Array[Vector3],
		mission_reward := 600, p_time_limit := 180.0) -> void:
	super(mission_id, mission_title, mission_reward)
	checkpoints = p_checkpoints
	time_limit = p_time_limit
	for i in checkpoints.size():
		add_objective("Reach the finish line" if i == checkpoints.size() - 1 else "Checkpoint %d" % (i + 1))


func _on_start() -> void:
	_current = 0
	for i in checkpoints.size():
		var last := i == checkpoints.size() - 1
		var marker := MissionMarker.new("cp_%d" % i, 5.0, Color("ff2222") if last else Color("ffff00"))
		manager.add_child(marker)
		marker.global_position = checkpoints[i]
		marker.visible = i == 0
		_markers.append(marker)


func _update(_delta: float) -> void:
	if _current >= checkpoints.size():
		return
	if Game.focus_position().distance_to(checkpoints[_current]) < 6.0:
		complete_objective_at(_current)
		_markers[_current].visible = false
		_current += 1
		if _current < checkpoints.size():
			_markers[_current].visible = true


func _on_end() -> void:
	for marker in _markers:
		if is_instance_valid(marker):
			marker.queue_free()
	_markers.clear()
