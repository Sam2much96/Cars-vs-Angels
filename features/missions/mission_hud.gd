extends CanvasLayer
## The mission panel (title, countdown, objectives) and the MISSION PASSED /
## MISSION FAILED banner. Port of the web version's src/Missions/MissionHUD.ts.

const TITLE_COLOR := Color("ffe066")
const TIMER_COLOR := Color("ff6644")
const DONE_COLOR := Color("44ff88")
const PASSED_COLOR := Color("44ff88")
const FAILED_COLOR := Color("ff3333")
const RESULT_SECONDS := 4.0

@onready var _panel: Control = $Panel
@onready var _title: Label = $Panel/Box/Title
@onready var _timer: Label = $Panel/Box/Timer
@onready var _objectives: VBoxContainer = $Panel/Box/Objectives
@onready var _result: Control = $Result
@onready var _headline: Label = $Result/Headline
@onready var _detail: Label = $Result/Detail

var _result_tween: Tween
var _time := 0.0


func _ready() -> void:
	_panel.hide()
	_result.hide()


## Shows the panel for `mission`, or hides it when null.
func set_mission(mission: Mission) -> void:
	if mission == null:
		_panel.hide()
		return
	_title.text = mission.title
	_timer.visible = mission.time_limit >= 0.0
	_panel.show()
	_panel.modulate.a = 0.0
	create_tween().tween_property(_panel, "modulate:a", 1.0, 0.3)
	update_mission(mission)


## Refreshes the countdown and the objectives.
func update_mission(mission: Mission) -> void:
	_time += get_process_delta_time()
	var remaining := mission.time_remaining()
	if remaining >= 0.0:
		var seconds := int(ceil(remaining))
		_timer.text = "%d:%02d" % [seconds / 60, seconds % 60]
		# Under 10 seconds the timer flashes.
		var flash := remaining < 10.0 and fmod(_time, 0.6) < 0.3
		_timer.modulate = Color(1, 0.2, 0.2) if flash else Color.WHITE
	_render_objectives(mission)


func _render_objectives(mission: Mission) -> void:
	while _objectives.get_child_count() < mission.objectives.size():
		var row := Label.new()
		row.add_theme_font_size_override("font_size", 14)
		row.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_objectives.add_child(row)
	for i in _objectives.get_child_count():
		var row := _objectives.get_child(i) as Label
		row.visible = i < mission.objectives.size()
		if not row.visible:
			continue
		var objective: Dictionary = mission.objectives[i]
		row.text = ("✓ " if objective.completed else "○ ") + objective.label
		row.modulate = DONE_COLOR if objective.completed else Color(1, 1, 1, 0.85)


## The banner in the middle of the screen, for four seconds.
func show_result(passed: bool, mission_title: String, reward := 0, reason := "") -> void:
	if passed:
		_headline.text = "MISSION PASSED"
		_headline.add_theme_color_override("font_color", PASSED_COLOR)
		_detail.text = ("+$" + preload("res://features/hud/hud.gd").format_thousands(reward)) if reward > 0 else mission_title
		_detail.add_theme_color_override("font_color", Color.WHITE)
	else:
		_headline.text = "MISSION FAILED"
		_headline.add_theme_color_override("font_color", FAILED_COLOR)
		_detail.text = reason
		_detail.add_theme_color_override("font_color", Color(1, 1, 1, 0.7))
	if _result_tween:
		_result_tween.kill()
	_result.show()
	_result.modulate.a = 1.0
	_result.scale = Vector2(1.3, 1.3)
	_result_tween = create_tween()
	_result_tween.tween_property(_result, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_result_tween.tween_interval(RESULT_SECONDS - 0.4)
	_result_tween.tween_property(_result, "modulate:a", 0.0, 0.4)
	_result_tween.tween_callback(_result.hide)
