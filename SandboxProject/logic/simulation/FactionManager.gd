extends Node
# FactionManager.gd
# Autoload that runs in the background simulating diplomatic macro-actions

var active_factions: Dictionary = {}

func _ready() -> void:
	print("FactionManager: Initialized.")
	# Em um jogo real, carregaríamos do SQLite as facções ativas.

func process_factions_turn() -> void:
	# Chamado a cada Macro-Tick pelo MacroSimulationManager
	for faction_id in active_factions.keys():
		var faction: FactionData = active_factions[faction_id]
		
		# IA de Alto Nível (Grande Estratégia)
		for other_faction_id in faction.relations.keys():
			var relation = faction.relations[other_faction_id]
			
			if relation < -0.5:
				# Se a relação for terrível, há uma chance de declarar guerra formal
				if randf() < 0.05: # 5% de chance por turno de guerra
					declare_war(faction_id, other_faction_id)

func declare_war(faction_a: StringName, faction_b: StringName) -> void:
	# Trava a relação em -1.0
	var f_a: FactionData = active_factions[faction_a]
	var f_b: FactionData = active_factions[faction_b]
	f_a.relations[faction_b] = -1.0
	f_b.relations[faction_a] = -1.0
	
	print("WARNING: WAR DECLARED BETWEEN ", faction_a, " AND ", faction_b)
	EventBus.faction_war_declared.emit(faction_a, faction_b)
