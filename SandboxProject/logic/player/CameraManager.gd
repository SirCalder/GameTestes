extends Node
# CameraManager.gd — Autoload
# Manages switching between RTSCamera (strategy) and CombatCamera (action)

enum CameraMode { STRATEGY, COMBAT }

var current_mode: CameraMode = CameraMode.STRATEGY

var rts_camera: RTSCamera
var combat_camera: CombatCamera

# Transition
var _is_transitioning: bool = false

func _ready() -> void:
	print("CameraManager: Initialized. Press TAB to switch cameras.")

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		if event.keycode == KEY_TAB:
			toggle_camera()

func toggle_camera() -> void:
	if _is_transitioning:
		return
		
	if current_mode == CameraMode.STRATEGY:
		switch_to_combat()
	else:
		switch_to_strategy()

func switch_to_combat() -> void:
	if not _find_cameras():
		return
		
	# Get the target position — either the selected entity or where the RTS camera looks
	var target_pos = _get_combat_focus_point()
	
	combat_camera.set_follow_target(target_pos)
	
	# Smooth cinematic transition: tween from RTS position down to combat
	_is_transitioning = true
	combat_camera.global_position = rts_camera.global_position
	combat_camera.global_rotation = rts_camera.global_rotation
	
	# Activate combat camera
	rts_camera.current = false
	combat_camera.current = true
	
	current_mode = CameraMode.COMBAT
	
	# Let the CombatCamera's _process lerp handle the smooth transition naturally
	_is_transitioning = false
	
	print("CameraManager: Switched to COMBAT mode")

func switch_to_strategy() -> void:
	if not _find_cameras():
		return
		
	# Return the RTS camera to where it was, looking at where combat happened
	rts_camera.current = true
	combat_camera.current = false
	
	current_mode = CameraMode.STRATEGY
	
	print("CameraManager: Switched to STRATEGY mode")

func _get_combat_focus_point() -> Vector3:
	# Try to focus on the first selected entity
	var sel_manager = get_node_or_null("/root/Main/Player/SelectionManager")
	if sel_manager and not sel_manager.selected_entity_ids.is_empty():
		# In production: look up the position of the first selected entity
		# from FlockingSystem.agents_state
		# var entity_id = sel_manager.selected_entity_ids[0]
		# return MacroSimulationManager.get_entity_position(entity_id)
		pass
	
	# Fallback: project the center of the RTS camera view to the ground
	if rts_camera:
		var screen_center = rts_camera.get_viewport().get_visible_rect().size * 0.5
		var from = rts_camera.project_ray_origin(screen_center)
		var dir = rts_camera.project_ray_normal(screen_center)
		if dir.y != 0:
			var t = -from.y / dir.y
			return from + dir * t
			
	return Vector3.ZERO

func _find_cameras() -> bool:
	if not rts_camera:
		rts_camera = _find_node_of_type("RTSCamera")
	if not combat_camera:
		combat_camera = _find_node_of_type("CombatCamera")
		
	if not rts_camera or not combat_camera:
		push_warning("CameraManager: Could not find both cameras in the scene tree.")
		return false
	return true

func _find_node_of_type(type_name: String) -> Node:
	# Search the scene tree for the first node of this class
	var nodes = get_tree().get_nodes_in_group("cameras")
	for node in nodes:
		if node.get_class() == type_name or node.get_script() and node.get_script().get_global_name() == type_name:
			return node
	# Fallback: recursive search
	return _recursive_find(get_tree().root, type_name)

func _recursive_find(node: Node, type_name: String) -> Node:
	if node is RTSCamera and type_name == "RTSCamera":
		return node
	if node is CombatCamera and type_name == "CombatCamera":
		return node
	for child in node.get_children():
		var result = _recursive_find(child, type_name)
		if result:
			return result
	return null
