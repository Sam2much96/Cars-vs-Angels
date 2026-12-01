# *************************************************
# godot3-Cars-vs-Angels-game by INhumanity_arts
# Released under MIT License
# *************************************************
# Features:
# (1) Game HUD
# (2) Clock, cash and health in the GTA style font
# (3) Bound to the Game autoload's cash/health store (features/core)
# *************************************************

extends CanvasLayer

@onready var clockTimer : Timer = get_node("ClockTimer")
@onready var clockLabel : Label = get_node("TopLeft/time")
@onready var cashLabel : Label = get_node("TopLeft/cash2")
@onready var healthLabel : Label = get_node("TopLeft/health")
@onready var titleUI : Control = get_node("DialogPopup")

func _ready():
	titleUI.show()

	# The clock ticks every second, like the web version's HH:MM:SS clock.
	clockTimer.wait_time = 1.0
	if not clockTimer.timeout.is_connected(update_clock):
		clockTimer.timeout.connect(update_clock)
	update_clock()

	Game.cash_changed.connect(_on_cash_changed)
	Game.health_changed.connect(_on_health_changed)
	_on_cash_changed(Game.cash)
	_on_health_changed(Game.health)


func update_clock() -> void:
	var time = Time.get_datetime_dict_from_system()
	clockLabel.text = "%02d:%02d:%02d" % [time.hour, time.minute, time.second]


func _on_cash_changed(value: int) -> void:
	cashLabel.text = "$" + format_thousands(value)


func _on_health_changed(value: int) -> void:
	healthLabel.text = str(value)


## 1234567 -> "1,234,567" (the web version uses toLocaleString()).
static func format_thousands(value: int) -> String:
	var digits := str(abs(value))
	var out := ""
	while digits.length() > 3:
		out = "," + digits.right(3) + out
		digits = digits.left(digits.length() - 3)
	return ("-" if value < 0 else "") + digits + out
