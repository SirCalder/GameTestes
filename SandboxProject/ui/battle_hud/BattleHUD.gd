extends CanvasLayer
class_name BattleHUD

# BattleHUD.gd
# Generates the combat HUD procedurally to display Player Ship stats.

var player_bb: Blackboard

# UI References
var hp_bar: ProgressBar
var speed_label: Label
var port_ammo_label: Label
var port_cd_bar: ProgressBar
var starboard_ammo_label: Label
var starboard_cd_bar: ProgressBar
var special_label: Label
var special_cd_bar: ProgressBar

func _ready() -> void:
	_build_ui()

func _build_ui() -> void:
	# Main container
	var control = Control.new()
	control.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(control)

	# --- Bottom Left: Health and Speed ---
	var bl_panel = Panel.new()
	bl_panel.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	bl_panel.position = Vector2(20, -100) # Offset from bottom left
	bl_panel.size = Vector2(250, 80)
	control.add_child(bl_panel)

	hp_bar = ProgressBar.new()
	hp_bar.position = Vector2(10, 10)
	hp_bar.size = Vector2(230, 30)
	hp_bar.show_percentage = false
	var sb_fill = StyleBoxFlat.new()
	sb_fill.bg_color = Color(0.2, 0.8, 0.2)
	hp_bar.add_theme_stylebox_override("fill", sb_fill)
	bl_panel.add_child(hp_bar)

	var hp_label = Label.new()
	hp_label.text = "INTEGRIDADE DO CASCO"
	hp_label.position = Vector2(15, 15)
	hp_label.add_theme_color_override("font_shadow_color", Color.BLACK)
	bl_panel.add_child(hp_label)

	speed_label = Label.new()
	speed_label.position = Vector2(10, 45)
	speed_label.text = "Velocidade: 0 nós"
	bl_panel.add_child(speed_label)

	# --- Bottom Right: Weapons ---
	var br_panel = Panel.new()
	br_panel.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	br_panel.position = Vector2(-270, -140)
	br_panel.size = Vector2(250, 120)
	control.add_child(br_panel)

	# Port (Left)
	var port_label = Label.new()
	port_label.text = "BOMBORDO (Port)"
	port_label.position = Vector2(10, 10)
	br_panel.add_child(port_label)

	port_ammo_label = Label.new()
	port_ammo_label.text = "Munição: --"
	port_ammo_label.position = Vector2(10, 30)
	br_panel.add_child(port_ammo_label)

	port_cd_bar = ProgressBar.new()
	port_cd_bar.position = Vector2(130, 32)
	port_cd_bar.size = Vector2(100, 15)
	port_cd_bar.show_percentage = false
	br_panel.add_child(port_cd_bar)

	# Starboard (Right)
	var starboard_label = Label.new()
	starboard_label.text = "BORESTE (Starboard)"
	starboard_label.position = Vector2(10, 60)
	br_panel.add_child(starboard_label)

	starboard_ammo_label = Label.new()
	starboard_ammo_label.text = "Munição: --"
	starboard_ammo_label.position = Vector2(10, 80)
	br_panel.add_child(starboard_ammo_label)

	starboard_cd_bar = ProgressBar.new()
	starboard_cd_bar.position = Vector2(130, 82)
	starboard_cd_bar.size = Vector2(100, 15)
	starboard_cd_bar.show_percentage = false
	br_panel.add_child(starboard_cd_bar)

	# --- Bottom Center: Special Ability ---
	var bc_panel = Panel.new()
	bc_panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	bc_panel.position = Vector2(-100, -80)
	bc_panel.size = Vector2(200, 60)
	control.add_child(bc_panel)

	special_label = Label.new()
	special_label.text = "Habilidade [Q]"
	special_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	special_label.position = Vector2(0, 10)
	special_label.size = Vector2(200, 20)
	bc_panel.add_child(special_label)

	special_cd_bar = ProgressBar.new()
	special_cd_bar.position = Vector2(10, 35)
	special_cd_bar.size = Vector2(180, 15)
	special_cd_bar.show_percentage = false
	var sb_sp = StyleBoxFlat.new()
	sb_sp.bg_color = Color(0.8, 0.6, 0.1)
	special_cd_bar.add_theme_stylebox_override("fill", sb_sp)
	bc_panel.add_child(special_cd_bar)

func _process(_delta: float) -> void:
	if not player_bb:
		return

	# Update Health
	var hp = player_bb.get_var(&"current_health", 0.0)
	var max_hp = player_bb.get_var(&"max_health", 100.0)
	hp_bar.max_value = max_hp
	hp_bar.value = hp

	# Change color if low hp
	if hp < max_hp * 0.3:
		hp_bar.get_theme_stylebox("fill").bg_color = Color(0.8, 0.2, 0.2)
	else:
		hp_bar.get_theme_stylebox("fill").bg_color = Color(0.2, 0.8, 0.2)

	# Update Speed
	var vel = player_bb.get_var(&"velocity", Vector3.ZERO)
	var knots = vel.length() * 1.94384 # m/s to knots
	speed_label.text = "Velocidade: %.1f nós" % knots

	# Update Port Weapon
	var ammo_port = player_bb.get_var(&"ammo_count_port", 0)
	port_ammo_label.text = "Munição: %d" % ammo_port
	var cd_port_curr = player_bb.get_var(&"cooldown_port_current", 0.0)
	var cd_port_max = player_bb.get_var(&"cooldown_port_max", 1.0)
	port_cd_bar.max_value = cd_port_max
	# Invert value so it fills up as it's ready
	port_cd_bar.value = cd_port_max - cd_port_curr

	# Update Starboard Weapon
	var ammo_stbd = player_bb.get_var(&"ammo_count_starboard", 0)
	starboard_ammo_label.text = "Munição: %d" % ammo_stbd
	var cd_stbd_curr = player_bb.get_var(&"cooldown_starboard_current", 0.0)
	var cd_stbd_max = player_bb.get_var(&"cooldown_starboard_max", 1.0)
	starboard_cd_bar.max_value = cd_stbd_max
	starboard_cd_bar.value = cd_stbd_max - cd_stbd_curr

	# Update Special
	var special_type = player_bb.get_var(&"special_type", &"none")
	special_label.text = str(special_type).capitalize() + " [Q]"
	var sp_cd_curr = player_bb.get_var(&"special_cooldown_current", 0.0)
	var sp_cd_max = player_bb.get_var(&"special_cooldown_max", 1.0)
	
	if sp_cd_max > 0.0:
		special_cd_bar.max_value = sp_cd_max
		special_cd_bar.value = sp_cd_max - sp_cd_curr
