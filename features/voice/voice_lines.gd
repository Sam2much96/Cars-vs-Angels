extends Node
## The player's lines. The intro line plays half a second after the first click or
## touch: browsers only allow speech after the player has interacted with the page
## (game.ts' first `pointerdown` listener).

const INTRO := "Alright! Let's go kill a God!"

var _intro_done := false


func _input(event: InputEvent) -> void:
	if _intro_done:
		return
	var pressed := (event is InputEventMouseButton or event is InputEventScreenTouch \
			or event is InputEventKey) and event.is_pressed()
	if pressed:
		_intro_done = true
		get_tree().create_timer(0.5).timeout.connect(func(): VoiceActor.PLAYER.speak(INTRO))
