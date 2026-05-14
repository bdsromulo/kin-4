class_name Pieces
extends RefCounted

const ATTR_SHAPE := 0
const ATTR_COLOR := 1
const ATTR_SIZE := 2
const ATTR_FILL := 3

const ATTR_MASK := 0xF

static func bit(piece_id: int, attr: int) -> bool:
	return (piece_id >> attr) & 1 == 1

static func is_round(piece_id: int) -> bool: return bit(piece_id, ATTR_SHAPE)
static func is_light(piece_id: int) -> bool: return bit(piece_id, ATTR_COLOR)
static func is_large(piece_id: int) -> bool: return bit(piece_id, ATTR_SIZE)
static func is_solid(piece_id: int) -> bool: return bit(piece_id, ATTR_FILL)

static func shared_attrs(piece_ids: Array) -> int:
	if piece_ids.is_empty():
		return 0
	var and_p := ATTR_MASK
	var or_p := 0
	for p in piece_ids:
		and_p &= p
		or_p |= p
	return (and_p | (~or_p & ATTR_MASK)) & ATTR_MASK

static func popcount4(n: int) -> int:
	var c := 0
	for i in 4:
		if (n >> i) & 1:
			c += 1
	return c
