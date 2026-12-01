extends WorldEnvironment
## Day/night cycle: moves the sun, fades the light and swaps the sky.
##
## Port of the web version's src/Level/Daynightcycle.ts. `time_of_day` runs from 0
## to 1 over `day_duration` seconds (0 = midnight, 0.25 = 6:00, 0.5 = noon):
## - the sun orbits overhead, rising in the east at 0.25 and setting at 0.75;
## - the sun's and the ambient light's energy ease between the night, dawn, day
##   and dusk levels;
## - the sky switches between three HDR panoramas (day, dusk, night).
## The rain feature reads rain_amount(), which peaks in the evening.

@export var day_duration := 300.0
@export_range(0.0, 1.0) var time_of_day := 0.25
@export var sun: DirectionalLight3D
@export var day_sky: Texture2D
@export var dusk_sky: Texture2D
@export var night_sky: Texture2D

# Light levels by phase. The web version's three.js intensities (ambient 1.5 and
# directional 5 at midday) are scaled so midday is 1.0 in Godot.
const SUN_ENERGY := {"night": 0.0, "dawn": 0.2, "day": 1.0, "dusk": 0.2}
const AMBIENT_ENERGY := {"night": 0.03, "dawn": 0.27, "day": 1.0, "dusk": 0.27}

var _sky_material: PanoramaSkyMaterial
var _current_sky: Texture2D


func _ready() -> void:
	add_to_group("day_night")
	_sky_material = environment.sky.sky_material as PanoramaSkyMaterial
	_update()


func _process(delta: float) -> void:
	time_of_day = fposmod(time_of_day + delta / day_duration, 1.0)
	_update()


func _update() -> void:
	_update_sun()
	_update_light()
	_update_sky()


## The in-game time as "HH:MM".
func time_string() -> String:
	var minutes := int(time_of_day * 24.0 * 60.0)
	return "%02d:%02d" % [int(minutes / 60.0) % 24, minutes % 60]


## How hard it should be raining now, 0 to 1: fades in from 0.55, peaks from 0.65
## to 0.72, fades out by 0.80 (Daynightcycle.ts' updateRain).
func rain_amount() -> float:
	var t := time_of_day
	if t >= 0.55 and t < 0.65:
		return (t - 0.55) / 0.10
	if t >= 0.65 and t < 0.72:
		return 1.0
	if t >= 0.72 and t < 0.80:
		return 1.0 - (t - 0.72) / 0.08
	return 0.0


## Which sky to show (Daynightcycle.ts' getHDRSlot).
func sky_slot() -> String:
	var t := time_of_day
	if t < 0.20:
		return "night"
	if t < 0.55:
		return "day"
	if t < 0.70:
		return "dusk"
	return "night"


func _update_sun() -> void:
	if sun == null:
		return
	# The sun circles in the X/Y plane: below the horizon at midnight, overhead at noon.
	var angle := time_of_day * TAU - PI / 2.0
	var sun_dir := Vector3(cos(angle), sin(angle), 0.0)
	# At noon and midnight the sun is straight up or down, where UP cannot be the up vector.
	var up := Vector3.UP if absf(sun_dir.y) < 0.99 else Vector3.FORWARD
	sun.look_at_from_position(sun_dir * 400.0, Vector3.ZERO, up)
	sun.visible = sun_dir.y > -0.1


func _update_light() -> void:
	if sun:
		sun.light_energy = _phase_lerp(SUN_ENERGY)
	environment.ambient_light_energy = _phase_lerp(AMBIENT_ENERGY)
	environment.background_energy_multiplier = lerpf(0.35, 1.0, _phase_lerp(AMBIENT_ENERGY))


func _update_sky() -> void:
	var texture: Texture2D = {"day": day_sky, "dusk": dusk_sky, "night": night_sky}[sky_slot()]
	if texture and texture != _current_sky and _sky_material:
		_sky_material.panorama = texture
		_current_sky = texture


## Eases between the phase levels (Daynightcycle.ts' lerpPhase).
func _phase_lerp(levels: Dictionary) -> float:
	var t := time_of_day
	if t < 0.20:
		return levels.night
	if t < 0.30:
		return lerpf(levels.night, levels.dawn, (t - 0.20) / 0.10)
	if t < 0.45:
		return lerpf(levels.dawn, levels.day, (t - 0.30) / 0.15)
	if t < 0.55:
		return levels.day
	if t < 0.70:
		return lerpf(levels.day, levels.dusk, (t - 0.55) / 0.15)
	if t < 0.80:
		return lerpf(levels.dusk, levels.night, (t - 0.70) / 0.10)
	return levels.night
