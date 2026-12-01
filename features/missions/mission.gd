class_name Mission
extends RefCounted
## Base class for every mission: objectives, an optional time limit, and the
## complete / fail flow. Port of the web version's src/Missions/Mission.ts.
##
## A mission is complete as soon as all its objectives are done, and fails when
## its time runs out. Subclasses override _on_start(), _update(delta) and _on_end().

signal completed
signal failed(reason: String)

enum Status { IDLE, ACTIVE, COMPLETE, FAILED }

var id: String
var title: String
var reward: int
var status := Status.IDLE
## Each objective is {"label": String, "completed": bool}.
var objectives: Array[Dictionary] = []
## Seconds allowed, or -1 for no limit.
var time_limit := -1.0
var elapsed := 0.0
var fail_reason := "Mission failed"
## The MissionManager running this mission (set on register); gives access to the scene.
var manager: Node


func _init(mission_id: String, mission_title: String, mission_reward := 0) -> void:
	id = mission_id
	title = mission_title
	reward = mission_reward


## Starts (or restarts) the mission. A completed mission cannot be replayed.
func start() -> void:
	if status == Status.COMPLETE:
		return
	status = Status.ACTIVE
	elapsed = 0.0
	fail_reason = "Mission failed"
	for objective in objectives:
		objective.completed = false
	_on_start()


## Advances the timer and the mission logic; completes it once every objective is done.
func tick(delta: float) -> void:
	if status != Status.ACTIVE:
		return
	if time_limit >= 0.0:
		elapsed += delta
		if elapsed >= time_limit:
			fail("Time's up!")
			return
	_update(delta)
	if status == Status.ACTIVE and not objectives.is_empty() \
			and objectives.all(func(o): return o.completed):
		complete()


func complete() -> void:
	if status != Status.ACTIVE:
		return
	status = Status.COMPLETE
	_on_end()
	completed.emit()


func fail(reason := "Mission failed") -> void:
	if status != Status.ACTIVE:
		return
	status = Status.FAILED
	fail_reason = reason
	_on_end()
	failed.emit(reason)


## Seconds left, or -1 when there is no time limit.
func time_remaining() -> float:
	return maxf(0.0, time_limit - elapsed) if time_limit >= 0.0 else -1.0


## Share of objectives done, 0 to 1.
func progress() -> float:
	if objectives.is_empty():
		return 0.0
	return float(objectives.filter(func(o): return o.completed).size()) / objectives.size()


func is_active() -> bool:
	return status == Status.ACTIVE

func is_complete() -> bool:
	return status == Status.COMPLETE

func is_failed() -> bool:
	return status == Status.FAILED

func is_idle() -> bool:
	return status == Status.IDLE


# ── For subclasses ───────────────────────────────────────────────────────────

func _on_start() -> void:
	pass

func _update(_delta: float) -> void:
	pass

func _on_end() -> void:
	pass


func add_objective(label: String) -> void:
	objectives.append({"label": label, "completed": false})

func complete_objective_at(index: int) -> void:
	if index >= 0 and index < objectives.size():
		objectives[index].completed = true

func set_objective_label(index: int, label: String) -> void:
	if index >= 0 and index < objectives.size():
		objectives[index].label = label


## Helpers for missions that need parts of the scene.
func get_tree() -> SceneTree:
	return manager.get_tree() if manager else null

func angel_spawner() -> Node:
	return get_tree().get_first_node_in_group("angel_spawner")

static func flat_distance(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()
