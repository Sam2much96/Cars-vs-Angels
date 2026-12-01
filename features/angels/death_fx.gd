extends Node3D
## An angel's death: a pale-gold screen flash and a burst of golden sparks.
##
## Port of the web version's src/FX/AngelDeathFX.ts: 80 additive particles fly out
## at 4–13 m/s (biased upward), fall under a light gravity and fade over 1.6 s; the
## screen flashes #FFF8CC at 85 % and fades in 0.5 s.

@onready var _sparks: CPUParticles3D = $Sparks
@onready var _flash: ColorRect = $Flash/Rect


func _ready() -> void:
	_sparks.emitting = true
	_flash.modulate.a = 1.0
	create_tween().tween_property(_flash, "modulate:a", 0.0, 0.5)
	get_tree().create_timer(_sparks.lifetime + 0.2).timeout.connect(queue_free)
