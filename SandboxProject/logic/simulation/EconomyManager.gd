extends Node
# EconomyManager.gd
# Autoload that runs in the background simulating supply and demand

var active_cities: Dictionary = {}

func _ready() -> void:
	print("EconomyManager: Initialized.")

func process_economy_turn() -> void:
	# Chamado a cada Macro-Tick pelo MacroSimulationManager
	for city_id in active_cities.keys():
		var city: CityData = active_cities[city_id]
		
		# 1. Produzir Itens
		for item_id in city.production_focus.keys():
			var amount_produced = city.production_focus[item_id]
			
			if not city.market_inventory.has(item_id):
				city.market_inventory[item_id] = {"amount": 0.0, "base_price": 10.0, "current_price": 10.0}
				
			city.market_inventory[item_id]["amount"] += amount_produced
			
		# 2. Atualizar Preços (Lei de Oferta e Demanda)
		for item_id in city.market_inventory.keys():
			var inv_data = city.market_inventory[item_id]
			var amount = inv_data["amount"]
			var base_price = inv_data["base_price"]
			
			# Se tiver muito em estoque (Oferta alta), preço cai.
			# Se tiver pouco em estoque, preço sobe (até 3x o valor).
			# A fórmula usa um target de "100" como estoque neutro.
			var price_multiplier = clamp(100.0 / max(amount, 1.0), 0.2, 3.0)
			
			var new_price = base_price * price_multiplier
			inv_data["current_price"] = new_price
			
			# Opcional: Consumo natural pela população
			inv_data["amount"] = max(amount - (city.population * 0.01), 0.0)
			
			EventBus.market_price_changed.emit(city_id, item_id, new_price)
