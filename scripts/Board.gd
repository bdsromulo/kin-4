class_name Board
extends RefCounted

const LINES: Array = [
	[0, 1, 2, 3], [4, 5, 6, 7], [8, 9, 10, 11], [12, 13, 14, 15],
	[0, 4, 8, 12], [1, 5, 9, 13], [2, 6, 10, 14], [3, 7, 11, 15],
	[0, 5, 10, 15], [3, 6, 9, 12],
]

var cells: PackedInt32Array
var available: int
var in_hand: int
var to_act: int
var last_placer: int

func _init() -> void:
	cells = PackedInt32Array()
	cells.resize(16)
	for i in 16:
		cells[i] = -1
	available = 0xFFFF
	in_hand = -1
	to_act = 0
	last_placer = -1

func clone() -> Board:
	var b := Board.new()
	b.cells = cells.duplicate()
	b.available = available
	b.in_hand = in_hand
	b.to_act = to_act
	b.last_placer = last_placer
	return b

func empty_cells() -> Array:
	var out: Array = []
	for i in 16:
		if cells[i] == -1:
			out.append(i)
	return out

func available_pieces() -> Array:
	var out: Array = []
	for i in 16:
		if (available >> i) & 1:
			out.append(i)
	return out

func place(cell_index: int) -> void:
	cells[cell_index] = in_hand
	last_placer = to_act
	in_hand = -1

func give(piece_id: int) -> void:
	available &= ~(1 << piece_id)
	in_hand = piece_id
	to_act = 1 - to_act

func winning_line() -> Array:
	for line in LINES:
		var ps: Array = []
		var full := true
		for c in line:
			if cells[c] == -1:
				full = false
				break
			ps.append(cells[c])
		if full and Pieces.shared_attrs(ps) != 0:
			return line
	return []

func is_draw() -> bool:
	if winning_line().size() > 0:
		return false
	for c in cells:
		if c == -1:
			return false
	return in_hand == -1

func is_terminal() -> bool:
	return winning_line().size() > 0 or is_draw()
