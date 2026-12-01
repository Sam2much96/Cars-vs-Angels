extends Mission
## A template: pick up a package, then deliver it.
## Port of src/Missions/DeliverMission.ts (not used by the web game's missions):
## a cyan pickup marker, then an orange drop-off marker, each reached within 5 m.

var pickup: Vector3
var dropoff: Vector3
var _picked_up := false
var _pickup_marker: MissionMarker
var _dropoff_marker: MissionMarker


func _init(mission_id: String, mission_title: String, p_pickup: Vector3, p_dropoff: Vector3,
		mission_reward := 500, p_time_limit := 120.0) -> void:
	super(mission_id, mission_title, mission_reward)
	pickup = p_pickup
	dropoff = p_dropoff
	time_limit = p_time_limit
	add_objective("Pick up the package")
	add_objective("Deliver the package")


func _on_start() -> void:
	_picked_up = false
	_pickup_marker = MissionMarker.new("pickup", 4.0, Color("00ffff"))
	_dropoff_marker = MissionMarker.new("dropoff", 4.0, Color("ff8800"))
	manager.add_child(_pickup_marker)
	manager.add_child(_dropoff_marker)
	_pickup_marker.global_position = pickup
	_dropoff_marker.global_position = dropoff
	_dropoff_marker.visible = false


func _update(_delta: float) -> void:
	var where := Game.focus_position()
	if not _picked_up and where.distance_to(pickup) < 5.0:
		_picked_up = true
		complete_objective_at(0)
		_pickup_marker.visible = false
		_dropoff_marker.visible = true
	elif _picked_up and where.distance_to(dropoff) < 5.0:
		complete_objective_at(1)
		_dropoff_marker.visible = false


func _on_end() -> void:
	for marker in [_pickup_marker, _dropoff_marker]:
		if is_instance_valid(marker):
			marker.queue_free()
