extends Node
## Builds the navigation grid from the level's building boxes once the level is ready,
## and publishes it as Game.nav_grid (the web version's `new NavGrid(buildings.colBoxes)`).

@export var agent_radius := 1.0
## Draw blocked cells as red squares on the ground, for debugging.
@export var show_blocked_cells := false


func _ready() -> void:
	if Game.level == null:
		push_warning("Navigation: no level; the nav grid is empty.")
	var boxes: Array = Game.level.col_boxes if Game.level else []
	Game.nav_grid = NavGrid.new(boxes, agent_radius)
	if show_blocked_cells:
		_draw_blocked()


func _draw_blocked() -> void:
	var grid: NavGrid = Game.nav_grid
	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	var plane := PlaneMesh.new()
	plane.size = Vector2.ONE * NavGrid.CELL_SIZE * 0.9
	multimesh.mesh = plane
	var cells: Array[Vector2i] = []
	for r in NavGrid.CELLS:
		for c in NavGrid.CELLS:
			if not grid.is_walkable(Vector2i(c, r)):
				cells.append(Vector2i(c, r))
	multimesh.instance_count = cells.size()
	for i in cells.size():
		multimesh.set_instance_transform(i, Transform3D(Basis(), grid.to_world(cells[i], 0.1)))
	var view := MultiMeshInstance3D.new()
	view.multimesh = multimesh
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(1, 0, 0, 0.4)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	view.material_override = material
	add_child(view)
