extends Node
## Runs the missions: their markers in the city, the active mission, rewards and history.
##
## Port of the web version's src/Missions/MissionManager.ts and the mission set-up
## in game.ts. One mission runs at a time. Walking or driving into a marker starts
## its mission; completing it pays the reward, plays the jingle and removes the
## marker for good; failing it brings the marker back so the mission can be retried.

signal mission_completed(record: Dictionary)
signal mission_failed(record: Dictionary)

const AngelChase := preload("res://features/missions/types/angel_chase_mission.gd")
const KillAllAngels := preload("res://features/missions/types/kill_all_angels_mission.gd")
const KillNPCs := preload("res://features/missions/types/kill_npcs_mission.gd")
const Scout := preload("res://features/missions/types/scout_mission.gd")

## Register the four missions of the web game and their markers.
@export var register_default_missions := true

var _missions := {}
var _history := {}
var _active: Mission
var _markers: Array[MissionMarker] = []

@onready var hud: CanvasLayer = $HUD
@onready var _jingle: AudioStreamPlayer = $Jingle


func _ready() -> void:
	add_to_group("missions")
	_jingle.stream = MissionJingle.make()
	if register_default_missions:
		_register_defaults()


func _register_defaults() -> void:
	# game.ts: the missions and where their markers stand, near the player's spawn.
	register(AngelChase.new())
	add_marker("angel-chase-1", Vector3(-118, 1, 22), "Hunt the Angel", Color("ffff00"))
	register(KillAllAngels.new())
	add_marker("kill-all-angels", Vector3(-105, 1, 22), "Purge the Angels", Color("ff4400"))
	register(KillNPCs.new())
	add_marker("kill-npcs", Vector3(-118, 1, 30), "Eliminate Targets", Color("ff0055"))
	register(Scout.new())
	add_marker("scout-city-1", Vector3(-108, 1, 30), "Scout the City", Color("00ccff"))


func register(mission: Mission) -> void:
	mission.manager = self
	_missions[mission.id] = mission
	_history[mission.id] = {"id": mission.id, "title": mission.title, "status": "idle",
		"attempts": 0, "reward": mission.reward}
	mission.completed.connect(_on_completed.bind(mission))
	mission.failed.connect(_on_failed.bind(mission))


func add_marker(mission_id: String, position: Vector3, label := "", color := Color(1, 1, 0), radius := 5.0) -> MissionMarker:
	var marker := MissionMarker.new(mission_id, radius, color, label)
	add_child(marker)
	marker.global_position = position
	_markers.append(marker)
	return marker


## Starts a mission; false if another is running, it is unknown, or already completed.
func start_mission(mission_id: String) -> bool:
	if _active != null or not _missions.has(mission_id):
		return false
	var mission: Mission = _missions[mission_id]
	if mission.is_complete():
		return false
	_history[mission_id].attempts += 1
	_history[mission_id].status = "active"
	_active = mission
	mission.start()
	hud.set_mission(mission)
	_set_markers_visible(mission_id, false)
	return true


func _process(delta: float) -> void:
	if _active and _active.is_active():
		_active.tick(delta)
		if _active:
			hud.update_mission(_active)
	var where := Game.focus_position()
	for marker in _markers:
		marker.update_marker(delta, where, start_mission)


func _on_completed(mission: Mission) -> void:
	var record: Dictionary = _history[mission.id]
	record.status = "complete"
	Game.add_cash(mission.reward)
	_jingle.play()
	hud.show_result(true, mission.title, mission.reward)
	hud.set_mission(null)
	_active = null
	_set_markers_visible(mission.id, false)
	mission_completed.emit(record)


func _on_failed(reason: String, mission: Mission) -> void:
	var record: Dictionary = _history[mission.id]
	record.status = "failed"
	hud.show_result(false, mission.title, 0, reason)
	hud.set_mission(null)
	_active = null
	_set_markers_visible(mission.id, true)
	mission_failed.emit(record)


## Fails the running mission (used when the player dies).
func abort_active(reason := "Mission failed") -> void:
	if _active:
		_active.fail(reason)


func get_active() -> Mission:
	return _active


func get_history() -> Array:
	return _history.values()


func _set_markers_visible(mission_id: String, on: bool) -> void:
	for marker in _markers:
		if marker.mission_id == mission_id:
			marker.visible = on
