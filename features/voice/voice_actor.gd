class_name VoiceActor
extends RefCounted
## A character's voice, spoken with the platform's text-to-speech.
##
## Port of the web version's src/Dialogue/VoiceActor.ts, which wraps the browser's
## SpeechSynthesis; Godot's DisplayServer.tts_speak() uses the same browser engine
## in the web export and the system voices on desktop and mobile. Each character
## has its own pitch and rate so the voices sound different.

## The player (VoiceActor.ts' PlayerVoice).
static var PLAYER := VoiceActor.new(0.85, 0.9)
## The angels (AngelVoice; defined but not spoken in the web game either).
static var ANGEL := VoiceActor.new(1.5, 0.75)

var pitch := 1.0
var rate := 1.0
var volume := 80


func _init(p_pitch := 1.0, p_rate := 1.0) -> void:
	pitch = p_pitch
	rate = p_rate


## Says `text`, cutting off anything still being said.
func speak(text: String) -> void:
	if not ProjectSettings.get_setting("audio/general/text_to_speech", false):
		return
	var voices := DisplayServer.tts_get_voices_for_language("en")
	if voices.is_empty():
		voices = DisplayServer.tts_get_voices().map(func(v): return v.id)
	if voices.is_empty():
		return
	DisplayServer.tts_stop()
	DisplayServer.tts_speak(text, voices[0], volume, pitch, rate)


func stop() -> void:
	if ProjectSettings.get_setting("audio/general/text_to_speech", false):
		DisplayServer.tts_stop()
