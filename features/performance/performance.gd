extends Node
## Frame rate, physics rate, shadows and antialiasing by device.
##
## Port of the web version's mobile optimisations (game.ts and src/core/scene.ts):
## phones run physics at 30 Hz and cap the frame rate at 30 fps, with shadows and
## antialiasing off; desktops run at 60 with shadows and MSAA. The rain and the
## minimap scale themselves down on mobile too (see their READMEs).

@export var sun: DirectionalLight3D
@export var desktop_fps := 60
@export var mobile_fps := 30


func _ready() -> void:
	apply(Game.is_mobile)


func apply(mobile: bool) -> void:
	Engine.physics_ticks_per_second = 30 if mobile else 60
	Engine.max_physics_steps_per_frame = 4 if mobile else 8
	Engine.max_fps = mobile_fps if mobile else desktop_fps
	if sun:
		sun.shadow_enabled = not mobile
	get_viewport().msaa_3d = Viewport.MSAA_DISABLED if mobile else Viewport.MSAA_2X
