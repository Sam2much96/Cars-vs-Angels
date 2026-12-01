extends Node3D
## The main scene's root: reports the set-up steps to the title screen and
## announces when the world is ready (the web version's load-progress events and
## human-loaded, from game.ts' bootstrap).
##
## Godot loads the whole scene before its first frame, so the steps are reported
## over the first frames, and world_ready waits for a frame to be drawn so the
## title stays up while the first shaders compile.

const STEPS := [
	[15, "Loading city..."],
	[35, "Loading vehicle..."],
	[55, "Loading character..."],
	[75, "Spawning civilians..."],
	[90, "Preparing missions..."],
]


func _ready() -> void:
	for step in STEPS:
		Game.load_progress.emit(step[0], step[1])
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	Game.world_ready.emit()
