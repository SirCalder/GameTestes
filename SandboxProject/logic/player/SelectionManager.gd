extends Node
class_name SelectionManager

# Manages which entities are currently selected by the player.
# Works with headless entity IDs, NOT scene tree nodes.

signal selection_changed(selected_ids: Array)

var selected_entity_ids: Array[int] = []
var selection_box: SelectionBox
var camera: Camera3D

var _is_selecting: bool = false

func _ready() -> void:
	# Find the SelectionBox UI node (should be a child of a CanvasLayer)
	selection_box = get_node_or_null("/root/Main/UI/SelectionBox")

func _unhandled_input(event: InputEvent) -> void:
	if not camera:
		camera = get_viewport().get_camera_3d()
		if not camera:
			return
	
	if event is InputEventMouseButton:
		var mb = event as InputEventMouseButton
		
		# Left click: start box select
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_begin_selection(mb.position)
			else:
				_end_selection(mb.position)
				
	elif event is InputEventMouseMotion and _is_selecting:
		var mm = event as InputEventMouseMotion
		if selection_box:
			selection_box.update_selection(mm.position)

func _begin_selection(pos: Vector2) -> void:
	_is_selecting = true
	selected_entity_ids.clear()
	if selection_box:
		selection_box.begin_selection(pos)

func _end_selection(pos: Vector2) -> void:
	_is_selecting = false
	
	var rect = Rect2()
	if selection_box:
		rect = selection_box.end_selection()
	else:
		rect = Rect2(pos, Vector2.ONE)
	
	# Convert screen rect to world-space AABB for entity lookup
	_select_entities_in_rect(rect)
	selection_changed.emit(selected_entity_ids)

func _select_entities_in_rect(screen_rect: Rect2) -> void:
	# For a small click (no drag), treat it as a single-unit selection
	if screen_rect.size.length() < 5.0:
		_select_single_at_point(screen_rect.position + screen_rect.size * 0.5)
		return
	
	# For a box drag, project the 4 corners of the rectangle into the 3D world
	# and query the spatial grid for all entity IDs inside that frustum.
	var corners_3d: Array[Vector3] = []
	for corner in [screen_rect.position, 
				   Vector2(screen_rect.end.x, screen_rect.position.y),
				   screen_rect.end,
				   Vector2(screen_rect.position.x, screen_rect.end.y)]:
		var from = camera.project_ray_origin(corner)
		var dir = camera.project_ray_normal(corner)
		# Project to ground plane (y=0)
		if dir.y != 0:
			var t = -from.y / dir.y
			corners_3d.append(from + dir * t)
	
	if corners_3d.size() < 4:
		return
		
	# Build a 2D bounding box on the XZ plane from the projected corners
	var min_x = INF
	var max_x = -INF
	var min_z = INF
	var max_z = -INF
	for c in corners_3d:
		min_x = min(min_x, c.x)
		max_x = max(max_x, c.x)
		min_z = min(min_z, c.z)
		max_z = max(max_z, c.z)
	
	# Query all headless entities within this XZ bounding box
	# In production, this queries FlockingSystem.agents_state
	# For now, this is a placeholder that demonstrates the architecture
	selected_entity_ids = _query_spatial_grid(min_x, max_x, min_z, max_z)
	
	if selected_entity_ids.size() > 0:
		print("SelectionManager: Selected ", selected_entity_ids.size(), " entities")

func _select_single_at_point(screen_point: Vector2) -> void:
	var from = camera.project_ray_origin(screen_point)
	var dir = camera.project_ray_normal(screen_point)
	if dir.y != 0:
		var t = -from.y / dir.y
		var world_point = from + dir * t
		# Find closest entity to this world point (radius search)
		selected_entity_ids = _query_spatial_grid(
			world_point.x - 2.0, world_point.x + 2.0,
			world_point.z - 2.0, world_point.z + 2.0
		)

func _query_spatial_grid(min_x: float, max_x: float, min_z: float, max_z: float) -> Array[int]:
	# Placeholder: In production, iterate FlockingSystem.agents_state
	# and return IDs of agents whose position falls within the AABB.
	var results: Array[int] = []
	# Example logic (uncomment when FlockingSystem is populated):
	# for agent_id in flocking_system.agents_state.keys():
	#     var pos = flocking_system.agents_state[agent_id]["position"]
	#     if pos.x >= min_x and pos.x <= max_x and pos.z >= min_z and pos.z <= max_z:
	#         results.append(agent_id)
	return results
