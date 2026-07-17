extends Node
# DatabaseManager.gd
# Requires the 'godot-sqlite' plugin from AssetLib

const DB_PATH = "user://savegame.db"

# We use Object to avoid compile errors before the plugin is installed.
# Once installed, it's safe to cast to 'SQLite'
var db: Object

func _ready() -> void:
	_init_database()

func _init_database() -> void:
	if ClassDB.class_exists("SQLite"):
		db = ClassDB.instantiate("SQLite")
		db.path = DB_PATH
		db.open_db()
		_create_tables()
		print("DatabaseManager: SQLite DB opened at ", DB_PATH)
	else:
		push_warning("DatabaseManager: godot-sqlite plugin is not installed. Persistence is disabled.")

func _create_tables() -> void:
	# WorldState Table (saves the current tick and macro economy data)
	var table_world = {
		"id": {"data_type": "int", "primary_key": true, "auto_increment": true},
		"tick_number": {"data_type": "int"},
		"global_economy": {"data_type": "real"}
	}
	db.create_table("WorldState", table_world)
	
	# Entities Table (saves all the 10,000+ headless pirates/ships)
	var table_entities = {
		"id": {"data_type": "int", "primary_key": true},
		"base_resource": {"data_type": "text"},
		"health": {"data_type": "real"},
		"pos_x": {"data_type": "real"},
		"pos_y": {"data_type": "real"},
		"pos_z": {"data_type": "real"},
		"faction": {"data_type": "text"},
		"current_activity": {"data_type": "text"}
	}
	db.create_table("Entities", table_entities)

# Bulk insert/update for massive performance
# Call this from MacroSimulationManager in a background thread if possible!
func save_world_state(tick: int, entities: Dictionary) -> void:
	if not db: return
	
	# Group everything in a single Transaction. 
	# SQLite is 1000x faster doing 1 transaction of 10.000 rows than 10.000 transactions of 1 row.
	db.query("BEGIN TRANSACTION;")
	
	# Save World
	var world_data = {"tick_number": tick, "global_economy": 1.0}
	db.insert_row("WorldState", world_data)
	
	# Save Entities
	var rows_to_insert = []
	for entity_id in entities.keys():
		var bb = entities[entity_id] # Assuming we pass the LimboAI Blackboard or a similar struct
		rows_to_insert.append({
			"id": entity_id,
			"health": bb.get_var(&"current_health", 100.0),
			"pos_x": bb.get_var(&"position", Vector3.ZERO).x,
			"pos_y": bb.get_var(&"position", Vector3.ZERO).y,
			"pos_z": bb.get_var(&"position", Vector3.ZERO).z,
			"faction": bb.get_var(&"faction", "Neutral"),
			"current_activity": bb.get_var(&"current_activity", "idle")
		})
		
	# Clear old entities (Upsert is better, but clear/insert is simplest for demonstration)
	db.query("DELETE FROM Entities;")
	
	# insert_rows takes an Array of Dictionaries and performs a bulk insert automatically
	db.insert_rows("Entities", rows_to_insert)
	
	db.query("COMMIT;")
	print("DatabaseManager: Game saved successfully at tick ", tick)

# ─── Load ─────────────────────────────────────────────────

func has_save() -> bool:
	if not db:
		return false
	db.query("SELECT COUNT(*) as count FROM Entities;")
	if db.query_result.size() > 0:
		return db.query_result[0]["count"] > 0
	return false

func load_world_state() -> Dictionary:
	if not db:
		return {}
	
	# Load WorldState (latest tick)
	db.query("SELECT * FROM WorldState ORDER BY tick_number DESC LIMIT 1;")
	var world_state = {}
	if db.query_result.size() > 0:
		world_state = db.query_result[0]
	
	# Load all entities in a single query
	db.query("SELECT * FROM Entities;")
	var entities: Array = []
	for row in db.query_result:
		entities.append(row)
	
	var result = {
		"world_state": world_state,
		"entities": entities,
		"entity_count": entities.size()
	}
	
	print("DatabaseManager: Loaded ", entities.size(), " entities from save.")
	return result

func delete_save() -> void:
	if not db:
		return
	db.query("DELETE FROM Entities;")
	db.query("DELETE FROM WorldState;")
	print("DatabaseManager: Save data cleared.")
