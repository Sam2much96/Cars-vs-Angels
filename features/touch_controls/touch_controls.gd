extends CanvasLayer
## On-screen controls for touch screens: two floating joysticks and action buttons.
##
## Port of the web version's src/UI/Inputs/VirtualJoystick.tsx (VirtualJoystick and
## CameraJoystick) and the button cluster in src/UI/UI.tsx (VirtualButton.tsx):
## - a touch on the left half of the screen places the movement joystick there;
##   it presses the up/down/left/right actions with analogue strength, so it walks,
##   drives and moves in first-person mode like the keyboard does;
## - a touch on the right half places the camera joystick, which turns the orbit
##   camera (or aims in first-person mode);
## - FPS and Enter buttons, plus Fly and Land while in the car.

const RADIUS := 60.0
const KNOB := 0.38

## Show the controls even without a touch screen (for testing on a desktop).
@export var force_visible := false

var _sticks := {
	"move": {"index": -1, "origin": Vector2.ZERO, "pos": Vector2.ZERO},
	"look": {"index": -1, "origin": Vector2.ZERO, "pos": Vector2.ZERO},
}

@onready var _pad: Control = $Pad
@onready var _buttons: Control = $Buttons
@onready var _fly: Button = $Buttons/Fly
@onready var _land: Button = $Buttons/Land


func _ready() -> void:
	visible = force_visible or Game.is_mobile or DisplayServer.is_touchscreen_available()
	_pad.draw.connect(_draw_sticks)
	$Buttons/FPS.pressed.connect(_on_fps)
	$Buttons/Enter.pressed.connect(func(): Game.player.interact())
	_fly.pressed.connect(func(): Game.vehicle.fly())
	_land.pressed.connect(func(): Game.vehicle.land())
	Game.vehicle_entered.connect(_refresh_buttons)
	Game.vehicle_exited.connect(_refresh_buttons)
	Game.fps_mode_changed.connect(func(_on): _refresh_buttons())
	_refresh_buttons()


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventScreenTouch:
		var stick := "move" if event.position.x < get_viewport().get_visible_rect().size.x * 0.5 else "look"
		if event.pressed:
			if _sticks[stick].index == -1 and not _over_button(event.position):
				_sticks[stick] = {"index": event.index, "origin": event.position, "pos": event.position}
		else:
			for name in _sticks:
				if _sticks[name].index == event.index:
					_sticks[name].index = -1
					_apply(name)
	elif event is InputEventScreenDrag:
		for name in _sticks:
			if _sticks[name].index == event.index:
				_sticks[name].pos = event.position
				_apply(name)
	_pad.queue_redraw()


## The stick's offset in [-1, 1], x right and y down (VirtualJoystick.getAxis).
func axis(stick: String) -> Vector2:
	var s: Dictionary = _sticks[stick]
	if s.index == -1:
		return Vector2.ZERO
	return (s.pos - s.origin).limit_length(RADIUS) / RADIUS


func _apply(stick: String) -> void:
	var a := axis(stick)
	if stick == "move":
		_press("right", a.x)
		_press("left", -a.x)
		_press("down", a.y)
		_press("up", -a.y)
	else:
		if Game.camera:
			Game.camera.joystick_axis = a
		var fps := get_tree().get_first_node_in_group("fps")
		if fps:
			fps.look_axis = a


func _press(action: String, strength: float) -> void:
	if strength > 0.2:
		Input.action_press(action, strength)
	else:
		Input.action_release(action)


func _over_button(pos: Vector2) -> bool:
	for button in _buttons.get_children():
		if button is Control and button.visible and button.get_global_rect().has_point(pos):
			return true
	return false


func _on_fps() -> void:
	var fps := get_tree().get_first_node_in_group("fps")
	if fps:
		fps.toggle()


func _refresh_buttons() -> void:
	var driving := Game.is_driving()
	_fly.visible = driving
	_land.visible = driving
	var fps := get_tree().get_first_node_in_group("fps")
	_buttons.visible = not (fps and fps.active)


func _draw_sticks() -> void:
	for name in _sticks:
		var s: Dictionary = _sticks[name]
		if s.index == -1:
			continue
		var dark: bool = name == "look"
		var base := Color(0.15, 0.15, 0.15, 0.45) if dark else Color(0, 0, 0, 0.35)
		var rim := Color(0.6, 0.6, 0.6, 0.6) if dark else Color(1, 1, 1, 0.55)
		_pad.draw_circle(s.origin, RADIUS - 2.0, base)
		_pad.draw_arc(s.origin, RADIUS - 2.0, 0.0, TAU, 48, rim, 2.0)
		# Tick marks around the ring.
		for i in 8:
			var dir := Vector2.from_angle(i * TAU / 8.0)
			_pad.draw_line(s.origin + dir * RADIUS * 0.72, s.origin + dir * RADIUS * 0.92, rim, 2.0)
		var knob: Vector2 = s.origin + axis(name) * RADIUS
		_pad.draw_circle(knob, RADIUS * KNOB, Color(1, 1, 1, 0.75) if not dark else Color(0.55, 0.55, 0.55, 0.85))
