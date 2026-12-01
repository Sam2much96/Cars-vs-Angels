extends CanvasLayer
## The title screen shown while the game sets up: the logo, a loading label and
## progress bar, and the car sliding in. It fades out once the world is ready.
## Port of the web version's src/UI/TitleScreen.tsx and titlescreen.css.

@onready var _root: Control = $Root
@onready var _label: Label = $Root/Content/Label
@onready var _bar: ProgressBar = $Root/Content/Bar
@onready var _percent: Label = $Root/Content/Percent
@onready var _logo: Control = $Root/Content/Logo
@onready var _car: TextureRect = $Root/Car


func _ready() -> void:
	visible = true
	Game.load_progress.connect(_on_progress)
	Game.world_ready.connect(_on_world_ready, CONNECT_ONE_SHOT)
	# The car slides up and fades in over a second, then throbs gently.
	var rest := _car.position
	_car.position.y += 120.0
	_car.modulate.a = 0.0
	var slide := create_tween().set_parallel()
	slide.tween_property(_car, "position", rest, 1.0).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	slide.tween_property(_car, "modulate:a", 1.0, 1.0)
	_car.pivot_offset = _car.size * 0.5
	var throb := create_tween().set_loops()
	throb.tween_property(_car, "scale", Vector2(1.02, 1.02), 1.5).set_trans(Tween.TRANS_SINE).set_delay(1.0)
	throb.tween_property(_car, "scale", Vector2.ONE, 1.5).set_trans(Tween.TRANS_SINE)
	_logo.pivot_offset = _logo.size * 0.5
	var breathe := create_tween().set_loops()
	breathe.tween_property(_logo, "scale", Vector2(1.03, 1.03), 1.5).set_trans(Tween.TRANS_SINE)
	breathe.tween_property(_logo, "scale", Vector2.ONE, 1.5).set_trans(Tween.TRANS_SINE)


func _on_progress(percent: int, label: String) -> void:
	_bar.value = percent
	_percent.text = "%d%%" % percent
	_label.text = label.to_upper()


func _on_world_ready() -> void:
	_on_progress(100, "Ready")
	# A brief pause at 100 %, then a 0.8 s fade.
	var fade := create_tween()
	fade.tween_interval(0.3)
	fade.tween_property(_root, "modulate:a", 0.0, 0.8)
	fade.tween_callback(queue_free)
