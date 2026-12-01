extends Node
## Ads and audio focus.
##
## - Web export: shows the GameMonetize banner if the page has the SDK (the Godot 3
##   port's GameMonetize.gd), and mutes all sound while an ad plays and restores it
##   after — the web version's `gm-ad-pause` / `gm-ad-resume` events, which its
##   index.html dispatches from the SDK's SDK_GAME_PAUSE / SDK_GAME_START.
## - Everywhere: mutes all sound while the game is in the background (the web
##   version pauses its music on `visibilitychange`).
## The SDK itself is not part of the export; see README.md for adding it.

var _ad_playing := false
var _in_background := false
var _js_callbacks := []


func _ready() -> void:
	if not OS.has_feature("web"):
		return
	# Show the banner if the page defines ShowBanner() (as the Godot 3 port expected).
	JavaScriptBridge.eval("if (typeof ShowBanner === 'function') { ShowBanner(); }", true)
	var window := JavaScriptBridge.get_interface("window")
	var on_pause := JavaScriptBridge.create_callback(func(_args): _set_ad_playing(true))
	var on_resume := JavaScriptBridge.create_callback(func(_args): _set_ad_playing(false))
	_js_callbacks = [on_pause, on_resume]  # keep them alive
	window.addEventListener("gm-ad-pause", on_pause)
	window.addEventListener("gm-ad-resume", on_resume)


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_FOCUS_OUT, NOTIFICATION_APPLICATION_PAUSED:
			_in_background = true
			_apply()
		NOTIFICATION_APPLICATION_FOCUS_IN, NOTIFICATION_APPLICATION_RESUMED:
			_in_background = false
			_apply()


func _set_ad_playing(on: bool) -> void:
	_ad_playing = on
	_apply()


func _apply() -> void:
	AudioServer.set_bus_mute(AudioServer.get_bus_index("Master"), _ad_playing or _in_background)
