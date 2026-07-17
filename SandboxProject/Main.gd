extends Node3D
# Main.gd — Orquestrador principal do jogo.
# Usa MeshInstance3D para o jogador e MultiMeshInstance3D para as entidades de IA.

const PLAYER_ENTITY_ID: int = 99999
const AI_COUNT: int = 200  # Reduzido para começar mais leve

var rts_camera: Camera3D
var combat_camera: Node  # CombatCamera
var player_controller: Node  # PlayerShipController
var chunk_manager: Node

# Renderização
var _ai_multimesh: MultiMesh
var _ai_mmi: MultiMeshInstance3D
var _player_mesh_node: MeshInstance3D

# Referência ao Blackboard do jogador
var _player_bb: Blackboard

func _ready() -> void:
	print("Main: Iniciando...")
	_setup_environment()
	_setup_camera()
	_setup_terrain()
	_setup_floor()

	# Efeitos Visuais (Balas e Explosões)
	var proj_renderer = load("res://logic/rendering/ProjectileRenderer.gd").new()
	proj_renderer.name = "ProjectileRenderer"
	add_child(proj_renderer)

	await get_tree().process_frame

	_spawn_ai_ships()
	_spawn_player_ship()
	print("Main: Tudo pronto! Use WASD para mover, espaço para broadside, Q para especial.")

# ─── Ambiente ───────────────────────────────────────────────────────────────

func _setup_environment() -> void:
	var sun = DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation_degrees = Vector3(-55, 30, 0)
	sun.shadow_enabled = true
	add_child(sun)

	var env_node = WorldEnvironment.new()
	var env = Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky_mat = ProceduralSkyMaterial.new()
	var sky = Sky.new()
	sky.sky_material = sky_mat
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env_node.environment = env
	add_child(env_node)

# ─── Câmera ─────────────────────────────────────────────────────────────────

func _setup_camera() -> void:
	# Câmera simples em terceira pessoa (seguirá o jogador via _process)
	var cam = Camera3D.new()
	cam.name = "MainCamera"
	add_child(cam)
	cam.position = Vector3(0, 15, 20)
	cam.rotation_degrees.x = -30
	cam.make_current()
	rts_camera = cam

# ─── Terreno / Chão ─────────────────────────────────────────────────────────

func _setup_terrain() -> void:
	chunk_manager = load("res://logic/world/ChunkManager.gd").new()
	chunk_manager.player_camera = rts_camera
	add_child(chunk_manager)

func _setup_floor() -> void:
	# Plano de "oceano" simples como placeholder
	var plane_mesh = PlaneMesh.new()
	plane_mesh.size = Vector2(2000, 2000)
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0.05, 0.3, 0.6)
	mat.roughness = 0.1
	mat.metallic = 0.3
	plane_mesh.material = mat
	var floor_mi = MeshInstance3D.new()
	floor_mi.mesh = plane_mesh
	floor_mi.name = "OceanFloor"
	add_child(floor_mi)

# ─── Navios de IA (MultiMesh) ───────────────────────────────────────────────

func _spawn_ai_ships() -> void:
	print("Main: Criando ", AI_COUNT, " navios de IA...")

	# Mesh: caixa alongada simulando um casco de navio
	var hull_mesh = BoxMesh.new()
	hull_mesh.size = Vector3(1.5, 0.6, 4.0)
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0.55, 0.35, 0.15) # Marrom madeira
	hull_mesh.material = mat

	_ai_multimesh = MultiMesh.new()
	_ai_multimesh.mesh = hull_mesh
	_ai_multimesh.transform_format = MultiMesh.TRANSFORM_3D
	_ai_multimesh.instance_count = AI_COUNT

	_ai_mmi = MultiMeshInstance3D.new()
	_ai_mmi.multimesh = _ai_multimesh
	_ai_mmi.name = "AIShips"
	add_child(_ai_mmi)

	var spread = 150.0
	for i in range(AI_COUNT):
		var pos = Vector3(randf_range(-spread, spread), 0.0, randf_range(-spread, spread))
		var vel = Vector3(randf_range(-1, 1), 0, randf_range(-1, 1)).normalized() * randf_range(3.0, 8.0)

		var bb = Blackboard.new()
		bb.set_var(&"entity_id", i)
		bb.set_var(&"position", pos)
		bb.set_var(&"velocity", vel)
		bb.set_var(&"yaw", randf() * TAU)
		bb.set_var(&"current_health", 100.0)
		bb.set_var(&"max_health", 100.0)
		bb.set_var(&"is_dead", false)
		bb.set_var(&"faction", &"Pirates" if randf() > 0.5 else &"Navy")
		CombatManager.blackboard_registry[i] = bb

		# Posição inicial no MultiMesh
		var t = Transform3D(Basis().rotated(Vector3.UP, bb.get_var(&"yaw")), pos)
		_ai_multimesh.set_instance_transform(i, t)

	print("Main: ", AI_COUNT, " navios de IA prontos.")

# ─── Navio do Jogador ───────────────────────────────────────────────────────

func _spawn_player_ship() -> void:
	print("Main: Criando navio do jogador...")

	# Mesh do jogador: caixa branca/azul para destacar
	var hull_mesh = BoxMesh.new()
	hull_mesh.size = Vector3(2.0, 0.8, 5.0)
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0.9, 0.9, 1.0) # Quase branco
	mat.emission_enabled = true
	mat.emission = Color(0.2, 0.5, 1.0) * 0.3
	hull_mesh.material = mat

	_player_mesh_node = MeshInstance3D.new()
	_player_mesh_node.mesh = hull_mesh
	_player_mesh_node.name = "PlayerShip"
	add_child(_player_mesh_node)

	# Blackboard do jogador
	_player_bb = Blackboard.new()
	_player_bb.set_var(&"entity_id", PLAYER_ENTITY_ID)
	_player_bb.set_var(&"position", Vector3(0, 0, 0))
	_player_bb.set_var(&"velocity", Vector3.ZERO)
	_player_bb.set_var(&"forward_dir", -Vector3.FORWARD)
	_player_bb.set_var(&"yaw", 0.0)
	_player_bb.set_var(&"is_dead", false)
	_player_bb.set_var(&"max_speed", 14.0)
	_player_bb.set_var(&"acceleration", 5.0)
	_player_bb.set_var(&"deceleration", 7.0)
	_player_bb.set_var(&"turn_rate", 1.2)
	_player_bb.set_var(&"current_health", 500.0)
	_player_bb.set_var(&"max_health", 500.0)
	CombatManager.blackboard_registry[PLAYER_ENTITY_ID] = _player_bb

	# Controlador do jogador
	player_controller = PlayerShipController.new()
	player_controller.name = "PlayerShipController"
	add_child(player_controller)
	player_controller.setup(PLAYER_ENTITY_ID, _player_bb)

	# Interface (HUD)
	var battle_hud = load("res://ui/battle_hud/BattleHUD.gd").new()
	battle_hud.player_bb = _player_bb
	add_child(battle_hud)

	print("Main: Navio do jogador pronto!")

# ─── Loop Principal ─────────────────────────────────────────────────────────

func _process(delta: float) -> void:
	if not _player_bb:
		return

	# 1. Sincroniza mesh do jogador com o Blackboard
	var ppos: Vector3 = _player_bb.get_var(&"position", Vector3.ZERO)
	var pyaw: float = _player_bb.get_var(&"yaw", 0.0)
	_player_mesh_node.position = ppos
	_player_mesh_node.rotation.y = pyaw

	# 2. Câmera segue o jogador por trás
	var cam_offset = Vector3(sin(pyaw), 0.0, cos(pyaw)) * 18.0 + Vector3(0, 10, 0)
	rts_camera.position = rts_camera.position.lerp(ppos + cam_offset, delta * 4.0)
	rts_camera.look_at(ppos + Vector3(0, 1, 0), Vector3.UP)

	# 3. Move navios de IA (movimento simples de avanço)
	_update_ai_ships(delta)

func _update_ai_ships(delta: float) -> void:
	for i in range(AI_COUNT):
		if not CombatManager.blackboard_registry.has(i):
			continue
		var bb: Blackboard = CombatManager.blackboard_registry[i]
		if bb.get_var(&"is_dead", false):
			continue

		var pos: Vector3 = bb.get_var(&"position", Vector3.ZERO)
		var vel: Vector3 = bb.get_var(&"velocity", Vector3.ZERO)
		var yaw: float = bb.get_var(&"yaw", 0.0)

		# Navega levemente virando ao longo do tempo (patrulha simples)
		yaw += sin(Time.get_ticks_msec() * 0.0001 + i * 0.5) * 0.3 * delta
		vel = Vector3(sin(yaw), 0, cos(yaw)) * vel.length()
		pos += vel * delta

		# Mantém dentro dos limites
		pos.x = clampf(pos.x, -200, 200)
		pos.z = clampf(pos.z, -200, 200)

		bb.set_var(&"position", pos)
		bb.set_var(&"velocity", vel)
		bb.set_var(&"yaw", yaw)

		# Atualiza MultiMesh
		var t = Transform3D(Basis().rotated(Vector3.UP, yaw), pos)
		_ai_multimesh.set_instance_transform(i, t)
