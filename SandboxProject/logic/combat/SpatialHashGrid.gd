extends RefCounted
class_name SpatialHashGrid

# Divides 3D space into fixed-size cells for O(1) neighbour lookups.
# Only XZ plane is used (top-down strategy game).

var _cell_size: float
var _cells: Dictionary = {}  # Vector2i → Array[int] (entity IDs)

func _init(cell_size: float = 10.0) -> void:
	_cell_size = cell_size

func _cell_key(pos: Vector3) -> Vector2i:
	return Vector2i(int(floor(pos.x / _cell_size)), int(floor(pos.z / _cell_size)))

# ─── Public API ───────────────────────────────────────────

func clear() -> void:
	_cells.clear()

func insert(entity_id: int, pos: Vector3) -> void:
	var key = _cell_key(pos)
	if not _cells.has(key):
		_cells[key] = []
	_cells[key].append(entity_id)

func query_radius(pos: Vector3, radius: float) -> Array[int]:
	var results: Array[int] = []
	var cell_radius = int(ceil(radius / _cell_size))
	var center_key = _cell_key(pos)

	for dx in range(-cell_radius, cell_radius + 1):
		for dz in range(-cell_radius, cell_radius + 1):
			var key = Vector2i(center_key.x + dx, center_key.y + dz)
			if _cells.has(key):
				for id in _cells[key]:
					results.append(id)
	return results
