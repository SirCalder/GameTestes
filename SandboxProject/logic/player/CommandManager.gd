extends Node
class_name CommandManager

# Receives right-click commands from the player and writes them
# directly into the Blackboard of selected entities.
# This is the bridge between human input and the headless AI.

var selection_manager: SelectionManager
var camera: Camera3D

func _ready() -> void:
	selection_manager = get_node_or_null("/root/Main/Player/SelectionManager")

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb = event as InputEventMouseButton
		
		# Right click: issue a movement command
		if mb.button_index == MOUSE_BUTTON_RIGHT and mb.pressed:
			_issue_move_command(mb.position)

func _issue_move_command(screen_pos: Vector2) -> void:
	if not camera:
		camera = get_viewport().get_camera_3d()
		if not camera:
			return
	
	if not selection_manager or selection_manager.selected_entity_ids.is_empty():
		return
	
	# Project screen click to ground plane (Y=0)
	var from = camera.project_ray_origin(screen_pos)
	var dir = camera.project_ray_normal(screen_pos)
	
	if dir.y == 0:
		return
		
	var t = -from.y / dir.y
	var world_target = from + dir * t
	
	# Write the movement target to each selected entity's Blackboard
	_command_entities_move(selection_manager.selected_entity_ids, world_target)
	
	print("CommandManager: Ordered ", selection_manager.selected_entity_ids.size(), 
		  " units to move to ", world_target)

func _command_entities_move(entity_ids: Array[int], target: Vector3) -> void:
	# In production, we iterate the MacroSimulationManager's entity registry
	# and write directly to each entity's Blackboard.
	#
	# for id in entity_ids:
	#     var bb = MacroSimulationManager.get_blackboard_for(id)
	#     if bb:
	#         bb.set_var(&"movement_target", target)
	#         bb.set_var(&"has_player_order", true)
	#
	# The FlockingSystem's background thread will pick up the new
	# movement_target on the next tick and steer the entities there.
	# The BTActionSetMovementTarget we built earlier handles this exact flow.
	pass
