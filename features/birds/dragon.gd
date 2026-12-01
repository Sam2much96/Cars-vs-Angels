extends Node3D
## A dragon, flapping in place. Port of the web version's src/Characters/Dragon.ts,
## which loads dragon.glb but is not placed in the web game either. Instance
## dragon.tscn to use it; `animation` picks Flap, Idle or Walk.

@export var animation := "Flap"


func _ready() -> void:
	var players := find_children("*", "AnimationPlayer", true, false)
	if players.size() > 0 and players[0].has_animation(animation):
		players[0].get_animation(animation).loop_mode = Animation.LOOP_LINEAR
		players[0].play(animation)
