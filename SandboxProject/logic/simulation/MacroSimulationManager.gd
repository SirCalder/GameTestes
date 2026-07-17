extends Node
class_name MacroSimulationManager

# Headless Background Simulation Architecture
# This script does NOT attach to any visual node. It runs as a logic controller.

var _tick_timer: Timer
var current_tick: int = 0

var flocking_system: FlockingSystem
var flock_task_id: int = -1

# A grid or HashMap storing headless entity data
var overworld_grid: Dictionary = {}

func _ready() -> void:
	setup_tick_timer()
	flocking_system = FlockingSystem.new()
	print("Macro Simulation Manager Initialized with Multithreading support.")

func setup_tick_timer() -> void:
	_tick_timer = Timer.new()
	# For physics/movement we need a faster tick than 5s, maybe 0.1s for macro-movement
	_tick_timer.wait_time = 0.1 
	_tick_timer.autostart = true
	_tick_timer.timeout.connect(_on_tick)
	add_child(_tick_timer)

func _on_tick() -> void:
	# Don't start a new task if the old one is still running
	if WorkerThreadPool.is_task_completed(flock_task_id) or flock_task_id == -1:
		current_tick += 1
		# Prepare data for thread
		_prepare_flocking_data()
		
		# Offload to WorkerThreadPool
		flock_task_id = WorkerThreadPool.add_task(_process_flocking_thread, true, "FlockingCalculation")
		
		# Also process standard background simulation (economy etc) on a slower modulo
		if current_tick % 50 == 0: 
			_process_background_simulation()
			EventBus.macro_tick_processed.emit(current_tick)
			
		# Auto-Save to SQLite every 500 ticks
		if current_tick % 500 == 0:
			_auto_save_to_database()

func _auto_save_to_database() -> void:
	# Assume flocking_system.agents_state holds our blackboard dicts for simplicity
	# Offload database writing to a separate thread as well if possible, or run it here.
	if DatabaseManager.db != null:
		print("MacroSimulationManager: Initiating Auto-Save...")
		# Normally we'd use WorkerThreadPool for this too, but for simplicity here:
		DatabaseManager.save_world_state(current_tick, flocking_system.agents_state)

func _prepare_flocking_data() -> void:
	# Here we would populate flocking_system.agents_state with actual positions.
	# For now, it runs on whatever state is in flocking_system.
	pass

func _process_flocking_thread() -> void:
	# This function runs entirely on a background C++ thread!
	var delta = 0.1
	var new_state = flocking_system.process_flocking(delta)
	
	# We CANNOT update the SceneTree or Server APIs from this thread directly.
	# We must defer the update back to the main thread.
	call_deferred("_apply_flocking_results", new_state)

func _apply_flocking_results(new_state: Dictionary) -> void:
	# This runs safely on the main thread after the background task finishes.
	flocking_system.agents_state = new_state
	
	# Here we would update the MultiMeshManager and PhysicsServerManager 
	# with the new positions.
	
func _process_background_simulation() -> void:
	# Economy, faction wars, etc.
	if Engine.has_singleton("FactionManager"):
		FactionManager.process_factions_turn()
		
	if Engine.has_singleton("EconomyManager"):
		EconomyManager.process_economy_turn()
