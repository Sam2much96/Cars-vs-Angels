# Navigation grid

`features/navigation/nav_grid.gd` (class `NavGrid`) and `navigation.gd`, on the
`Navigation` node of `MainScene.tscn`.

Port of the web version's `src/Nav/NavGrid.ts`, which angels and civilians use to find their
way between buildings. The `Navigation` node builds the grid from the level's building
collision boxes when the game starts and publishes it as `Game.nav_grid`.

## The grid

| | Value | Web |
|---|---|---|
| Area | 400 × 400 m from (-200, -200) | `ORIGIN_X`, `ORIGIN_Z`, `EXTENT` |
| Cell | 2 m (200 × 200 cells) | `CELL_SIZE` |
| Blocked | every cell under a building's `col_*` box, grown by `agent_radius` (1 m) on each side | `_markBox` |
| Moves | 8 directions, octile heuristic | `DIRS`, `_octile` |

The search itself is Godot's `AStarGrid2D` (the web version implements A* with its own heap).
Rotated boxes block their flat bounding box, as in the web version. Buildings outside the
400 m square are ignored.

## API

| Method | Web | Returns |
|---|---|---|
| `find_path(from, to)` | `findPath` | waypoints ending exactly at `to`, or `[]` if unreachable. A start or end inside a building's margin is moved to the nearest free cell (up to 5 cells away). Only the first, every third and the last waypoint are kept (`_pullString`), so paths can clip building corners slightly, as in the web version. |
| `snap_to_walkable(pos, max_search = 10)` | `snapToWalkable` | `pos` if walkable, else the centre of the nearest walkable cell |
| `random_walkable_point(rect, y)` | — | a random walkable point inside `rect` (x/z bounds), for wandering |
| `is_walkable(cell)`, `to_cell(pos)`, `to_world(cell, y)` | `_walkable`, `_toCell`, `_toWorld` | cell helpers |

A path across the city (26 waypoints) takes about 0.4 ms.

## Debugging

Set `show_blocked_cells` on the `Navigation` node to draw every blocked cell as a red square
on the ground.
