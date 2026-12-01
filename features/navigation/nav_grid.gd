class_name NavGrid
extends RefCounted
## A walkability grid over the city, with A* paths between any two points.
##
## Port of the web version's src/Nav/NavGrid.ts on top of Godot's AStarGrid2D:
## a 400 × 400 m area from (-200, -200), in 2 m cells; cells under a building's
## collision box (grown by the agent radius) are blocked; paths move in eight
## directions with an octile heuristic and keep every third waypoint.

const ORIGIN := Vector2(-200, -200)
const EXTENT := 400.0
const CELL_SIZE := 2.0
const CELLS := int(EXTENT / CELL_SIZE)  # 200 per side

var astar := AStarGrid2D.new()


## `col_boxes` is the level's list of {position, size, basis}.
func _init(col_boxes: Array, agent_radius := 1.0) -> void:
	astar.region = Rect2i(0, 0, CELLS, CELLS)
	astar.cell_size = Vector2(CELL_SIZE, CELL_SIZE)
	astar.offset = ORIGIN + Vector2(CELL_SIZE, CELL_SIZE) * 0.5  # cell centres
	astar.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ALWAYS
	astar.default_compute_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	astar.default_estimate_heuristic = AStarGrid2D.HEURISTIC_OCTILE
	astar.update()
	for box in col_boxes:
		_mark_box(box, agent_radius)


func _mark_box(box: Dictionary, inflate: float) -> void:
	var half_x: float = box.size.x * 0.5 + inflate
	var half_z: float = box.size.z * 0.5 + inflate
	var basis: Basis = box.basis
	# Flat bounding box of the (possibly rotated) box.
	var ext_x := absf(basis.x.x) * half_x + absf(basis.z.x) * half_z
	var ext_z := absf(basis.x.z) * half_x + absf(basis.z.z) * half_z
	var pos: Vector3 = box.position
	var c0 := maxi(0, floori((pos.x - ext_x - ORIGIN.x) / CELL_SIZE))
	var c1 := mini(CELLS - 1, ceili((pos.x + ext_x - ORIGIN.x) / CELL_SIZE))
	var r0 := maxi(0, floori((pos.z - ext_z - ORIGIN.y) / CELL_SIZE))
	var r1 := mini(CELLS - 1, ceili((pos.z + ext_z - ORIGIN.y) / CELL_SIZE))
	for r in range(r0, r1 + 1):
		for c in range(c0, c1 + 1):
			astar.set_point_solid(Vector2i(c, r))


func to_cell(pos: Vector3) -> Vector2i:
	return Vector2i(floori((pos.x - ORIGIN.x) / CELL_SIZE), floori((pos.z - ORIGIN.y) / CELL_SIZE))


func to_world(cell: Vector2i, y: float) -> Vector3:
	var p := astar.get_point_position(cell)
	return Vector3(p.x, y, p.y)


func is_walkable(cell: Vector2i) -> bool:
	return astar.is_in_boundsv(cell) and not astar.is_point_solid(cell)


## The centre of the nearest walkable cell to `pos` (unchanged if already walkable).
func snap_to_walkable(pos: Vector3, max_search := 10) -> Vector3:
	var cell := to_cell(pos)
	if is_walkable(cell):
		return pos
	var found := _nearest_walkable(cell, max_search)
	return to_world(found, pos.y) if found != Vector2i(-1, -1) else pos


## A* path from `from` to `to`: a list of waypoints ending at `to`, or [] if unreachable.
func find_path(from: Vector3, to: Vector3) -> Array[Vector3]:
	var start := _clamp_cell(to_cell(from))
	var end := _clamp_cell(to_cell(to))
	# A start or end inside a building's margin is moved to the nearest free cell.
	if not is_walkable(start):
		var s := _nearest_walkable(start, 5)
		if s != Vector2i(-1, -1):
			start = s
	if not is_walkable(end):
		var e := _nearest_walkable(end, 5)
		if e != Vector2i(-1, -1):
			end = e
	if start == end:
		return [to]
	var cells := astar.get_id_path(start, end)
	if cells.is_empty():
		return []
	var raw: Array[Vector3] = []
	for cell in cells:
		raw.append(to_world(cell, to.y))
	raw[-1] = to
	return _pull_string(raw)


## A random walkable point inside `rect` (x/z bounds), for wandering.
func random_walkable_point(rect: Rect2, y := 2.0) -> Vector3:
	var p := Vector3.ZERO
	for attempt in 20:
		p = Vector3(randf_range(rect.position.x, rect.end.x), y, randf_range(rect.position.y, rect.end.y))
		p = snap_to_walkable(p)
		if is_walkable(to_cell(p)):
			return p
	return p


func _nearest_walkable(cell: Vector2i, max_search: int) -> Vector2i:
	for d in range(1, max_search + 1):
		for dc in range(-d, d + 1):
			for dr in range(-d, d + 1):
				var c := cell + Vector2i(dc, dr)
				if is_walkable(c):
					return c
	return Vector2i(-1, -1)


func _clamp_cell(cell: Vector2i) -> Vector2i:
	return Vector2i(clampi(cell.x, 0, CELLS - 1), clampi(cell.y, 0, CELLS - 1))


## Keeps the first point, every third one after it, and the last (NavGrid.ts' _pullString).
static func _pull_string(path: Array[Vector3]) -> Array[Vector3]:
	if path.size() <= 3:
		return path
	var out: Array[Vector3] = [path[0]]
	var i := 3
	while i < path.size() - 1:
		out.append(path[i])
		i += 3
	out.append(path[-1])
	return out
