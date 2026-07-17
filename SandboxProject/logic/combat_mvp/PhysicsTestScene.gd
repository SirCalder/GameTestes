extends Node3D
# PhysicsTestScene.gd
# Procedurally builds the Physics Combat MVP DOJO

func _ready() -> void:
	# Capture mouse for free-look camera
	Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)
	_setup_environment()
	_setup_arena()
	_spawn_interactables()
	await _spawn_fighters()
	print("PhysicsTestScene: Dojo Ready!")

func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		if Input.get_mouse_mode() == Input.MOUSE_MODE_CAPTURED:
			Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		else:
			Input.set_mouse_mode(Input.MOUSE_MODE_CAPTURED)

func _setup_environment() -> void:
	var sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-45, 45, 0)
	sun.shadow_enabled = true
	add_child(sun)

	var env_node = WorldEnvironment.new()
	var env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.5, 0.7, 0.9) # Sky blue
	env_node.environment = env
	add_child(env_node)

func _setup_arena() -> void:
	# Floor
	var floor_body = StaticBody3D.new()
	var floor_mesh = MeshInstance3D.new()
	var bmesh = BoxMesh.new()
	bmesh.size = Vector3(20, 1, 20)
	var mat = StandardMaterial3D.new()
	mat.albedo_color = Color(0.4, 0.3, 0.2) # Wood
	bmesh.material = mat
	floor_mesh.mesh = bmesh
	
	var col = CollisionShape3D.new()
	var shape = BoxShape3D.new()
	shape.size = bmesh.size
	col.shape = shape
	
	floor_body.add_child(floor_mesh)
	floor_body.add_child(col)
	floor_body.position.y = -0.5
	add_child(floor_body)
	
	# Invisible walls to keep them from falling off
	for w in range(4):
		var wall = StaticBody3D.new()
		var wcol = CollisionShape3D.new()
		var wshape = BoxShape3D.new()
		wshape.size = Vector3(20, 10, 1) if w < 2 else Vector3(1, 10, 20)
		wcol.shape = wshape
		wall.add_child(wcol)
		
		if w == 0: wall.position = Vector3(0, 5, 10)
		if w == 1: wall.position = Vector3(0, 5, -10)
		if w == 2: wall.position = Vector3(10, 5, 0)
		if w == 3: wall.position = Vector3(-10, 5, 0)
		add_child(wall)

func _spawn_interactables() -> void:
	for i in range(5):
		var barrel = RigidBody3D.new()
		barrel.add_to_group("hittable")
		barrel.mass = 20.0
		var m = MeshInstance3D.new()
		var cm = CylinderMesh.new()
		cm.height = 1.0
		cm.top_radius = 0.5
		cm.bottom_radius = 0.5
		var cmat = StandardMaterial3D.new()
		cmat.albedo_color = Color(0.6, 0.4, 0.2)
		cm.material = cmat
		m.mesh = cm
		
		var col = CollisionShape3D.new()
		var cshape = CylinderShape3D.new()
		cshape.height = 1.0
		cshape.radius = 0.5
		col.shape = cshape
		
		barrel.add_child(m)
		barrel.add_child(col)
		barrel.position = Vector3(randf_range(-5, 5), 5.0, randf_range(-5, 5))
		add_child(barrel)

func _spawn_fighters() -> void:
	var player = PlayerFighter.new()
	player.add_to_group("player")
	player.position = Vector3(0, 2, 5)
	add_child(player)

	# ── External Camera (must be sibling of player, NOT child) ──
	var cam_rig = load("res://logic/combat_mvp/ThirdPersonCamera.gd").new()
	cam_rig.name = "ThirdPersonCamera"
	add_child(cam_rig)
	# Wait one frame so player has a valid global_position before cam snaps
	await get_tree().process_frame
	cam_rig.follow_target = player
	cam_rig.global_position = player.global_position + Vector3(0, 1.3, 0)
	player.cam_rig = cam_rig


	# ── Brute: Slow, Heavy, hits HARD ───────────────────────
	var brute = EnemyFighter.new()
	brute.rpg_strength = 10.0
	brute.rpg_agility = 0.8
	brute.rpg_endurance = 6.0
	brute.health = 180.0
	brute.strafe_chance = 0.2
	brute.chase_range = 14.0
	brute.attack_range = 2.5
	brute.apply_stats()
	brute.position = Vector3(-4, 2, -5)
	add_child(brute)
	# ── Rogue: Fast, Light, strafes constantly ───────────────
	var rogue = EnemyFighter.new()
	rogue.rpg_strength = 1.5
	rogue.rpg_agility = 9.0
	rogue.rpg_endurance = 1.0
	rogue.health = 60.0
	rogue.strafe_chance = 0.85
	rogue.chase_range = 16.0
	rogue.attack_range = 2.0
	rogue.apply_stats()
	rogue.position = Vector3(4, 2, -5)
	add_child(rogue)

	_build_hud(player, [brute, rogue], [180.0, 60.0])

var _hud_player: Node = null
var _hud_enemies: Array = []
var _hud_bars: Array = []
var _hud_player_bar: Control = null
var _hud_enemy_max_hp: Array = []

func _build_hud(player: Node, enemies: Array, max_hps: Array) -> void:
	_hud_player = player
	_hud_enemies = enemies
	_hud_enemy_max_hp = max_hps

	var canvas = CanvasLayer.new()
	add_child(canvas)

	var root = Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	canvas.add_child(root)

	# Player bar
	var player_panel = _make_bar_panel(root, "VOCE", Color(0.2, 0.6, 1.0))
	player_panel.position = Vector2(20, 20)
	_hud_player_bar = player_panel.get_node("BarBg/bar")

	# Enemy bars
	var enemy_names = ["BRUTO", "LADINO"]
	var enemy_colors = [Color(0.9, 0.15, 0.1), Color(0.1, 0.9, 0.2)]
	for i in range(enemies.size()):
		var panel = _make_bar_panel(root, enemy_names[i], enemy_colors[i])
		panel.position = Vector2(20, 80 + i * 60)
		_hud_bars.append(panel.get_node("BarBg/bar"))

	# Controls hint
	var hint = Label.new()
	hint.text = "LMB: Soco  |  RMB: Agarrar / Arremessar  |  ESC: Liberar mouse"
	hint.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	hint.position = Vector2(20, -36)
	hint.add_theme_color_override("font_color", Color(1, 1, 1, 0.7))
	root.add_child(hint)

func _make_bar_panel(parent: Control, label_text: String, color: Color) -> Panel:
	var panel = Panel.new()
	panel.custom_minimum_size = Vector2(210, 48)
	var ps = StyleBoxFlat.new()
	ps.bg_color = Color(0, 0, 0, 0.55)
	ps.set_corner_radius_all(6)
	panel.add_theme_stylebox_override("panel", ps)
	parent.add_child(panel)

	var lbl = Label.new()
	lbl.text = label_text
	lbl.position = Vector2(8, 4)
	lbl.add_theme_color_override("font_color", color)
	panel.add_child(lbl)

	var bg = Panel.new()
	bg.name = "BarBg"
	bg.position = Vector2(8, 28)
	bg.size = Vector2(194, 12)
	var bgs = StyleBoxFlat.new()
	bgs.bg_color = Color(0.15, 0.15, 0.15, 0.9)
	bgs.set_corner_radius_all(4)
	bg.add_theme_stylebox_override("panel", bgs)
	panel.add_child(bg)

	var bar = Panel.new()
	bar.name = "bar"
	bar.position = Vector2(0, 0)
	bar.size = Vector2(194, 12)
	var brs = StyleBoxFlat.new()
	brs.bg_color = color
	brs.set_corner_radius_all(4)
	bar.add_theme_stylebox_override("panel", brs)
	bg.add_child(bar)

	return panel

func _process(_delta: float) -> void:
	if _hud_player_bar and is_instance_valid(_hud_player):
		var pct = clamp(_hud_player.health / 100.0, 0.0, 1.0)
		_hud_player_bar.size.x = 194.0 * pct

	for i in range(_hud_bars.size()):
		if i >= _hud_enemies.size(): break
		var enemy = _hud_enemies[i]
		var bar = _hud_bars[i]
		if bar and is_instance_valid(enemy):
			var max_hp = _hud_enemy_max_hp[i] if i < _hud_enemy_max_hp.size() else 100.0
			bar.size.x = 194.0 * clamp(enemy.health / max_hp, 0.0, 1.0)
