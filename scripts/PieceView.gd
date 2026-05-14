class_name PieceView
extends Control

signal pressed(piece_id: int)

@export var piece_id: int = -1
@export var interactive: bool = false
@export var selected: bool = false

var _hovered: bool = false

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP if interactive else Control.MOUSE_FILTER_IGNORE
	resized.connect(queue_redraw)
	ThemeManager.theme_changed.connect(queue_redraw)

func set_piece(id: int) -> void:
	piece_id = id
	queue_redraw()

func set_selected(v: bool) -> void:
	selected = v
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if not interactive or piece_id < 0:
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			pressed.emit(piece_id)
	elif event is InputEventScreenTouch:
		var st := event as InputEventScreenTouch
		if st.pressed:
			pressed.emit(piece_id)

func _on_mouse_entered() -> void:
	_hovered = true
	queue_redraw()

func _on_mouse_exited() -> void:
	_hovered = false
	queue_redraw()

func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_ENTER:
		_on_mouse_entered()
	elif what == NOTIFICATION_MOUSE_EXIT:
		_on_mouse_exited()

func _draw() -> void:
	if piece_id < 0:
		return
	var rect := Rect2(Vector2.ZERO, size)
	var center := rect.size * 0.5
	var min_side: float = min(rect.size.x, rect.size.y)
	var is_large := Pieces.is_large(piece_id)
	var scale_factor: float = 0.70 if is_large else 0.45
	if _hovered and interactive:
		scale_factor *= 1.05
	var radius: float = min_side * scale_factor * 0.5
	var color: Color = ThemeManager.get_color("piece_light") if Pieces.is_light(piece_id) else ThemeManager.get_color("piece_dark")
	var is_round := Pieces.is_round(piece_id)
	var is_solid := Pieces.is_solid(piece_id)
	var stroke_w: float = max(4.0, min_side * 0.07)

	if selected:
		var glow_color := ThemeManager.get_color("highlight")
		glow_color.a = 0.35
		_draw_shape(center, radius * 1.18, is_round, true, glow_color, stroke_w)

	if is_solid:
		_draw_shape(center, radius, is_round, true, color, stroke_w)
	else:
		_draw_shape(center, radius, is_round, false, color, stroke_w)

func _draw_shape(center: Vector2, radius: float, is_round: bool, filled: bool, color: Color, stroke_w: float) -> void:
	if is_round:
		if filled:
			draw_circle(center, radius, color)
		else:
			draw_arc(center, radius - stroke_w * 0.5, 0.0, TAU, 48, color, stroke_w, true)
	else:
		var side := radius * 2.0 * 0.92
		var rect := Rect2(center - Vector2(side, side) * 0.5, Vector2(side, side))
		if filled:
			draw_rect(rect, color, true)
		else:
			draw_rect(rect, color, false, stroke_w)
