extends Node
# SaveLoadManager.gd — Autoload
# Orchestrates the full Save/Load/New Game cycle,
# bridging DatabaseManager with all runtime systems.

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		# F5 = Quick Save, F9 = Quick Load
		if event.keycode == KEY_F5:
			save_game()
		elif event.keycode == KEY_F9:
			load_game()

# ─── New Game ─────────────────────────────────────────────

func new_game(world_seed: int = -1) -> void:
	print("SaveLoadManager: Starting NEW GAME...")
	
	# Clear any existing save
	DatabaseManager.delete_save()
	
	# Set a new world seed
	if world_seed == -1:
		world_seed = randi()
	WorldGenerator.elevation_noise.seed = world_seed
	WorldGenerator.moisture_noise.seed = world_seed + 1000
	
	# Reset the macro simulation tick
	# MacroSimulationManager is not an Autoload, so we emit an event
	# and let the scene handle resetting it.
	
	# Clear all runtime registries
	CombatManager.blackboard_registry.clear()
	CombatManager._active_projectiles.clear()
	FactionManager.active_factions.clear()
	EconomyManager.active_cities.clear()
	
	print("SaveLoadManager: New game world ready with seed ", world_seed)

# ─── Save Game ────────────────────────────────────────────

func save_game() -> void:
	if not DatabaseManager.db:
		push_warning("SaveLoadManager: Cannot save — database not available.")
		return
	
	EventBus.save_started.emit()
	print("SaveLoadManager: Saving game...")
	
	# Grab the current tick from the blackboard registry metadata
	# In production, MacroSimulationManager would expose its current_tick
	var current_tick: int = 0
	
	# Delegate the heavy lifting to DatabaseManager
	DatabaseManager.save_world_state(current_tick, CombatManager.blackboard_registry)
	
	EventBus.save_completed.emit()
	print("SaveLoadManager: Save complete!")

# ─── Load Game ────────────────────────────────────────────

func load_game() -> void:
	if not DatabaseManager.db:
		push_warning("SaveLoadManager: Cannot load — database not available.")
		return
	
	if not DatabaseManager.has_save():
		push_warning("SaveLoadManager: No save file found.")
		return
	
	print("SaveLoadManager: Loading game...")
	
	# Phase 1 (Main Thread): Read raw data from SQLite — fast I/O
	var save_data: Dictionary = DatabaseManager.load_world_state()
	
	if save_data.is_empty():
		push_warning("SaveLoadManager: Save data is empty.")
		return
	
	# Phase 2: Reconstruct the world from raw data
	_reconstruct_world(save_data)

func _reconstruct_world(save_data: Dictionary) -> void:
	# Clear current runtime state
	CombatManager.blackboard_registry.clear()
	CombatManager._active_projectiles.clear()
	
	# Restore the world tick
	var world_state: Dictionary = save_data.get("world_state", {})
	var restored_tick: int = world_state.get("tick_number", 0)
	
	# Reconstruct each entity's Blackboard from the database rows
	var entities: Array = save_data.get("entities", [])
	
	for entity_row in entities:
		var entity_id: int = entity_row.get("id", 0)
		
		# Create a fresh Blackboard and populate it from saved data
		var bb = Blackboard.new()
		bb.set_var(&"entity_id", entity_id)
		bb.set_var(&"current_health", entity_row.get("health", 100.0))
		bb.set_var(&"position", Vector3(
			entity_row.get("pos_x", 0.0),
			entity_row.get("pos_y", 0.0),
			entity_row.get("pos_z", 0.0)
		))
		bb.set_var(&"faction", StringName(entity_row.get("faction", "Neutral")))
		bb.set_var(&"current_activity", StringName(entity_row.get("current_activity", "idle")))
		bb.set_var(&"is_dead", false)
		
		# Re-register in the CombatManager's blackboard registry
		CombatManager.blackboard_registry[entity_id] = bb
	
	EventBus.world_loaded.emit(restored_tick)
	print("SaveLoadManager: World reconstructed! ", entities.size(),
		  " entities restored at tick ", restored_tick)
