class_name BotAI
extends RefCounted

const WIN_SCORE := 100000.0

var bot_player: int = 1
var max_depth: int = 4

func _init(player_index: int, depth: int) -> void:
	bot_player = player_index
	max_depth = depth

func choose_place(board: Board) -> int:
	var best_cell := -1
	var best_score := -INF
	var alpha := -INF
	var beta := INF
	var cells := board.empty_cells()
	for cell in cells:
		var next_state := board.clone()
		next_state.place(cell)
		var score := _minimax(next_state, max_depth - 1, alpha, beta, next_state.to_act == bot_player)
		if score > best_score:
			best_score = score
			best_cell = cell
		alpha = max(alpha, best_score)
	if best_cell == -1 and cells.size() > 0:
		best_cell = cells[0]
	return best_cell

func choose_gift(board: Board) -> int:
	var best_piece := -1
	var best_score := -INF
	var alpha := -INF
	var beta := INF
	var pieces := board.available_pieces()
	for p in pieces:
		var next_state := board.clone()
		next_state.give(p)
		var score := _minimax(next_state, max_depth - 1, alpha, beta, next_state.to_act == bot_player)
		if score > best_score:
			best_score = score
			best_piece = p
		alpha = max(alpha, best_score)
	if best_piece == -1 and pieces.size() > 0:
		best_piece = pieces[0]
	return best_piece

func _minimax(state: Board, depth: int, alpha: float, beta: float, is_max: bool) -> float:
	var win := state.winning_line()
	if win.size() > 0:
		var win_bonus := WIN_SCORE + depth
		return win_bonus if state.last_placer == bot_player else -win_bonus
	if state.is_draw():
		return 0.0
	if depth == 0:
		return _evaluate(state)

	if state.in_hand != -1:
		var cells := state.empty_cells()
		if is_max:
			var best := -INF
			for c in cells:
				var nxt := state.clone()
				nxt.place(c)
				var s := _minimax(nxt, depth - 1, alpha, beta, nxt.to_act == bot_player)
				best = max(best, s)
				alpha = max(alpha, best)
				if beta <= alpha: break
			return best
		else:
			var best := INF
			for c in cells:
				var nxt := state.clone()
				nxt.place(c)
				var s := _minimax(nxt, depth - 1, alpha, beta, nxt.to_act == bot_player)
				best = min(best, s)
				beta = min(beta, best)
				if beta <= alpha: break
			return best
	else:
		var pieces := state.available_pieces()
		if pieces.is_empty():
			return _evaluate(state)
		if is_max:
			var best := -INF
			for p in pieces:
				var nxt := state.clone()
				nxt.give(p)
				var s := _minimax(nxt, depth - 1, alpha, beta, nxt.to_act == bot_player)
				best = max(best, s)
				alpha = max(alpha, best)
				if beta <= alpha: break
			return best
		else:
			var best := INF
			for p in pieces:
				var nxt := state.clone()
				nxt.give(p)
				var s := _minimax(nxt, depth - 1, alpha, beta, nxt.to_act == bot_player)
				best = min(best, s)
				beta = min(beta, best)
				if beta <= alpha: break
			return best

func _evaluate(state: Board) -> float:
	var score := 0.0
	for line in Board.LINES:
		var placed: Array = []
		for c in line:
			if state.cells[c] != -1:
				placed.append(state.cells[c])
		if placed.is_empty():
			score += 2.0
			continue
		var shared := Pieces.shared_attrs(placed)
		if shared == 0:
			continue
		var attr_bits := Pieces.popcount4(shared)
		var n := placed.size()
		match n:
			1: score += 1.0 * attr_bits
			2: score += 4.0 * attr_bits
			3:
				var threat := 30.0 * attr_bits
				if state.in_hand != -1:
					var hand_shares := (state.in_hand & shared) | (~state.in_hand & shared)
					if hand_shares != 0 and (state.to_act == bot_player):
						threat += 200.0
					elif hand_shares != 0 and (state.to_act != bot_player):
						threat -= 200.0
				score += threat
	if state.in_hand != -1:
		if state.to_act == bot_player:
			if _has_winning_placement(state):
				score += 500.0
		else:
			if _has_winning_placement(state):
				score -= 500.0
	return score

func _has_winning_placement(state: Board) -> bool:
	var piece := state.in_hand
	for cell in state.empty_cells():
		var nxt := state.clone()
		nxt.place(cell)
		if nxt.winning_line().size() > 0:
			return true
	return false
