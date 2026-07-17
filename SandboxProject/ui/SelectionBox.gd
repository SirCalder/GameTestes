extends Control
class_name SelectionBox

# The visual green rectangle that appears when dragging to select units

var start_pos: Vector2 = Vector2.ZERO
var end_pos: Vector2 = Vector2.ZERO
var is_dragging: bool = false

const BOX_COLOR = Color(0.0, 1.0, 0.3, 0.15)
const BORDER_COLOR = Color(0.0, 1.0, 0.3, 0.8)
const BORDER_WIDTH = 1.5

func _ready() -> void:
	# This Control must cover the entire screen
	set_anchors_preset(PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _draw() -> void:
	if not is_dragging:
		return
		
	var rect = _get_selection_rect()
	draw_rect(rect, BOX_COLOR, true)    # Fill
	draw_rect(rect, BORDER_COLOR, false, BORDER_WIDTH)  # Border

func begin_selection(pos: Vector2) -> void:
	start_pos = pos
	end_pos = pos
	is_dragging = true
	queue_redraw()

func update_selection(pos: Vector2) -> void:
	end_pos = pos
	queue_redraw()

func end_selection() -> Rect2:
	is_dragging = false
	queue_redraw()
	return _get_selection_rect()

func _get_selection_rect() -> Rect2:
	var top_left = Vector2(min(start_pos.x, end_pos.x), min(start_pos.y, end_pos.y))
	var size = (end_pos - start_pos).abs()
	return Rect2(top_left, size)
