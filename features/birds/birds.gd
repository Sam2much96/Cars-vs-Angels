extends Node3D
## Birds circling over the city.
##
## Port of the web version's src/Level/Birds.ts: eight birds, each flying a circle
## of its own (centre, radius, altitude, speed and starting angle), facing along
## its path and flapping.

@export var bird_scene: PackedScene
@export var bird_scale := 0.6
@export var flap_animation := "Flap"

## Each bird's circle (Birds.ts' BIRD_CONFIGS): centre x/z, radius, altitude, speed in rad/s, start angle.
const FLIGHTS := [
	{"cx": -50, "cz": 30, "r": 80, "alt": 32, "speed": 0.20, "phase": 0.0},
	{"cx": 20, "cz": -40, "r": 65, "alt": 38, "speed": 0.28, "phase": 1.1},
	{"cx": -90, "cz": -60, "r": 55, "alt": 26, "speed": 0.35, "phase": 2.3},
	{"cx": 70, "cz": 50, "r": 70, "alt": 44, "speed": 0.22, "phase": 0.7},
	{"cx": -20, "cz": 80, "r": 45, "alt": 30, "speed": 0.40, "phase": 3.5},
	{"cx": 30, "cz": -20, "r": 90, "alt": 50, "speed": 0.18, "phase": 1.9},
	{"cx": -60, "cz": -30, "r": 60, "alt": 36, "speed": 0.30, "phase": 4.2},
	{"cx": 50, "cz": 70, "r": 50, "alt": 28, "speed": 0.38, "phase": 0.4},
]

var _birds: Array[Dictionary] = []


func _ready() -> void:
	for flight in FLIGHTS:
		var bird: Node3D = bird_scene.instantiate()
		bird.scale = Vector3.ONE * bird_scale
		add_child(bird)
		var anim := bird.find_children("*", "AnimationPlayer", true, false)
		if anim.size() > 0 and anim[0].has_animation(flap_animation):
			anim[0].get_animation(flap_animation).loop_mode = Animation.LOOP_LINEAR
			anim[0].play(flap_animation)
		_birds.append({"node": bird, "angle": float(flight.phase), "flight": flight})
		_place(_birds[-1])


func _process(delta: float) -> void:
	for bird in _birds:
		bird.angle += bird.flight.speed * delta
		_place(bird)


func _place(bird: Dictionary) -> void:
	var f: Dictionary = bird.flight
	var a: float = bird.angle
	bird.node.position = Vector3(f.cx + f.r * cos(a), f.alt, f.cz + f.r * sin(a))
	# Face along the circle: the tangent is (-sin a, cos a).
	bird.node.rotation.y = atan2(-sin(a), cos(a))
