extends Control

const PieceViewScene := preload("res://scripts/PieceView.gd")

enum Phase { SELECT, PLACE, ENDED }

var board: Board
var history: Array = []
var bot_ai: BotAI
var mode: String = "bot"
var human_player: int = 0
var phase: int = Phase.SELECT
var cells_ui: Array = []
var bank_slots: Array = []
var pending_piece_view: PieceView
var bot_thinking: bool = false

func _ready() -> void:
	mode = GameState.last_mode
	board = Board.new()
	history.clear()
	if mode == "bot":
		bot_ai = BotAI.new(1, GameState.bot_depth)
	_build_bg()
	_apply_theme()
	ThemeManager.theme_changed.connect(_apply_theme)
	$Top/Back.pressed.connect(_on_back)
	$Top/Undo.pressed.connect(_on_undo)
	_build_board_grid()
	_build_bank()
	_refresh_ui()
	_maybe_bot_turn()

func _build_bg() -> void:
	if has_node("BG"):
		return
	var bg := ColorRect.new()
	bg.name = "BG"
	bg.anchor_right = 1.0
	bg.anchor_bottom = 1.0
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)
	move_child(bg, 0)

func _apply_theme() -> void:
	($BG as ColorRect).color = ThemeManager.get_color("bg")
	$Top/Turn.add_theme_color_override("font_color", ThemeManager.get_color("text"))
	for b in [$Top/Back, $Top/Undo]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = ThemeManager.get_color("button")
		sb.corner_radius_top_left = 8
		sb.corner_radius_top_right = 8
		sb.corner_radius_bottom_left = 8
		sb.corner_radius_bottom_right = 8
		sb.content_margin_left = 12
		sb.content_margin_right = 12
		sb.content_margin_top = 8
		sb.content_margin_bottom = 8
		b.add_theme_stylebox_override("normal", sb)
		b.add_theme_color_override("font_color", ThemeManager.get_color("text"))
	$BoardArea/BoardBG.color = ThemeManager.get_color("bg")
	for c in cells_ui:
		_paint_cell(c)

func _build_board_grid() -> void:
	var grid: GridContainer = $BoardArea/Grid
	grid.columns = 4
	grid.add_theme_constant_override("h_separation", 8)
	grid.add_theme_constant_override("v_separation", 8)
	for i in 16:
		var cell := Panel.new()
		cell.custom_minimum_size = Vector2(64, 64)
		cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cell.size_flags_vertical = Control.SIZE_EXPAND_FILL
		cell.mouse_filter = Control.MOUSE_FILTER_STOP
		var pv := PieceView.new()
		pv.name = "Piece"
		pv.anchor_right = 1.0
		pv.anchor_bottom = 1.0
		pv.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cell.add_child(pv)
		cell.gui_input.connect(_on_cell_input.bind(i))
		cell.set_meta("index", i)
		cell.set_meta("highlight", false)
		grid.add_child(cell)
		cells_ui.append(cell)
		_paint_cell(cell)

func _paint_cell(cell: Panel) -> void:
	var sb := StyleBoxFlat.new()
	var highlight: bool = cell.get_meta("highlight", false)
	sb.bg_color = ThemeManager.get_color("victory") if highlight else ThemeManager.get_color("cell")
	sb.corner_radius_top_left = 8
	sb.corner_radius_top_right = 8
	sb.corner_radius_bottom_left = 8
	sb.corner_radius_bottom_right = 8
	cell.add_theme_stylebox_override("panel", sb)

func _build_bank() -> void:
	var grid: GridContainer = $Bottom/Bank
	grid.columns = 8
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	for child in grid.get_children():
		child.queue_free()
	bank_slots.clear()
	for i in 16:
		var pv := PieceView.new()
		pv.custom_minimum_size = Vector2(56, 56)
		pv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		pv.piece_id = i
		pv.interactive = true
		pv.pressed.connect(_on_bank_pressed)
		grid.add_child(pv)
		bank_slots.append(pv)

func _on_bank_pressed(piece_id: int) -> void:
	if phase != Phase.SELECT or bot_thinking:
		return
	if not _human_to_act():
		return
	if (board.available >> piece_id) & 1 == 0:
		return
	_save_history()
	board.give(piece_id)
	phase = Phase.PLACE
	_refresh_ui()
	_maybe_bot_turn()

func _on_cell_input(event: InputEvent, idx: int) -> void:
	if phase != Phase.PLACE or bot_thinking:
		return
	if not _human_to_act():
		return
	if board.cells[idx] != -1:
		return
	var click := false
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		click = mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed
	elif event is InputEventScreenTouch:
		click = (event as InputEventScreenTouch).pressed
	if not click:
		return
	_perform_place(idx)

func _perform_place(idx: int) -> void:
	board.place(idx)
	_animate_place(cells_ui[idx])
	_after_action()

func _animate_place(cell: Panel) -> void:
	var pv: PieceView = cell.get_node("Piece")
	pv.set_piece(board.cells[cell.get_meta("index")])
	pv.scale = Vector2(0.6, 0.6)
	pv.pivot_offset = pv.size * 0.5
	var tw := create_tween()
	tw.tween_property(pv, "scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func _after_action() -> void:
	var win_line := board.winning_line()
	if win_line.size() > 0:
		_end_game(win_line)
		return
	if board.is_draw():
		_end_game([])
		return
	phase = Phase.SELECT
	_refresh_ui()
	_maybe_bot_turn()

func _maybe_bot_turn() -> void:
	if mode != "bot":
		return
	if phase == Phase.ENDED:
		return
	if board.to_act != 1 - human_player and phase == Phase.SELECT:
		return
	if phase == Phase.PLACE and board.to_act != 1 - human_player:
		return
	if phase == Phase.SELECT and board.to_act != 1 - human_player:
		return
	if _human_to_act():
		return
	bot_thinking = true
	$Top/Turn.text = "Bot está pensando..."
	await get_tree().create_timer(0.25).timeout
	if phase == Phase.PLACE:
		var cell := bot_ai.choose_place(board)
		board.place(cell)
		_animate_place(cells_ui[cell])
		bot_thinking = false
		_after_action()
	elif phase == Phase.SELECT:
		var piece := bot_ai.choose_gift(board)
		board.give(piece)
		phase = Phase.PLACE
		bot_thinking = false
		_refresh_ui()
		_maybe_bot_turn()

func _human_to_act() -> bool:
	if mode == "local":
		return true
	return board.to_act == human_player

func _refresh_ui() -> void:
	for i in 16:
		var cell: Panel = cells_ui[i]
		var pv: PieceView = cell.get_node("Piece")
		pv.set_piece(board.cells[i])
	for i in 16:
		var pv: PieceView = bank_slots[i]
		var avail := (board.available >> i) & 1 == 1
		pv.visible = avail or board.in_hand == i
		pv.modulate.a = 1.0 if avail else 0.35
		pv.set_selected(board.in_hand == i)
		pv.interactive = avail and phase == Phase.SELECT and _human_to_act()
		pv.mouse_filter = Control.MOUSE_FILTER_STOP if pv.interactive else Control.MOUSE_FILTER_IGNORE
	_update_turn_label()

func _update_turn_label() -> void:
	if phase == Phase.ENDED:
		return
	var who: String
	if mode == "bot":
		who = "Você" if _human_to_act() else "Bot"
	else:
		who = "Jogador " + str(board.to_act + 1)
	if phase == Phase.SELECT:
		$Top/Turn.text = who + ": escolha uma peça para o adversário"
	else:
		$Top/Turn.text = who + ": posicione a peça recebida"

func _save_history() -> void:
	history.append(board.clone())
	if history.size() > 40:
		history.pop_front()

func _on_undo() -> void:
	if mode != "bot" or bot_thinking or history.is_empty():
		return
	board = history.pop_back()
	phase = Phase.SELECT if board.in_hand == -1 else Phase.PLACE
	_refresh_ui()

func _on_back() -> void:
	get_tree().change_scene_to_file("res://scenes/Home.tscn")

func _end_game(win_line: Array) -> void:
	phase = Phase.ENDED
	GameState.winning_line = win_line
	if win_line.is_empty():
		GameState.last_result = "Empate"
	else:
		for idx in win_line:
			cells_ui[idx].set_meta("highlight", true)
			_paint_cell(cells_ui[idx])
			_pulse(cells_ui[idx])
		if mode == "bot":
			GameState.last_result = "Você venceu!" if board.last_placer == human_player else "Bot venceu!"
		else:
			GameState.last_result = "Jogador " + str(board.last_placer + 1) + " venceu!"
	await get_tree().create_timer(1.6).timeout
	get_tree().change_scene_to_file("res://scenes/Victory.tscn")

func _pulse(cell: Panel) -> void:
	var tw := create_tween().set_loops(3)
	tw.tween_property(cell, "modulate", Color(1.4, 1.4, 1.0, 1), 0.25)
	tw.tween_property(cell, "modulate", Color(1, 1, 1, 1), 0.25)
