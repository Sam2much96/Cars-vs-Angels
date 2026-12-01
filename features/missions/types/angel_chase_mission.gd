extends Mission
## Hunt the Angel: kill one angel within two minutes ($5 000).
## Port of src/Missions/AngelChaseMission.ts. The angel appears at one of eight
## points around the city, chosen at random.

const SPAWNS := [
	Vector3(-60, 4, 80), Vector3(50, 4, -30), Vector3(-120, 4, -60), Vector3(70, 4, 100),
	Vector3(-30, 4, -120), Vector3(100, 4, -80), Vector3(20, 4, 60), Vector3(-90, 4, 10),
]


func _init() -> void:
	super("angel-chase-1", "Hunt the Angel", 5000)
	time_limit = 120.0
	add_objective("Kill the Angel")


func _on_start() -> void:
	Game.angel_defeated.connect(_on_angel_defeated)
	angel_spawner().spawn("hunt-angel", SPAWNS.pick_random())


func _on_angel_defeated(_id: String) -> void:
	if is_active():
		complete_objective_at(0)


func _on_end() -> void:
	Game.angel_defeated.disconnect(_on_angel_defeated)
	angel_spawner().clear()
