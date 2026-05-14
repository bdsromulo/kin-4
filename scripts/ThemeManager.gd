extends Node

signal theme_changed

const THEMES := {
	"forest": {
		"bg": Color("#1C2B1E"),
		"cell": Color("#243328"),
		"cell_hover": Color("#2E4234"),
		"piece_light": Color("#7EC87A"),
		"piece_dark": Color("#C8A87E"),
		"highlight": Color("#A8E6A3"),
		"victory": Color("#FFD700"),
		"text": Color("#E8F0E5"),
		"text_dim": Color("#9AB39A"),
		"accent": Color("#7EC87A"),
		"button": Color("#2E4234"),
	},
	"stone": {
		"bg": Color("#1A1A1A"),
		"cell": Color("#2A2A2A"),
		"cell_hover": Color("#3A3A3A"),
		"piece_light": Color("#D8C9A8"),
		"piece_dark": Color("#1F1F1F"),
		"highlight": Color("#F0E5C8"),
		"victory": Color("#E8C56C"),
		"text": Color("#E8E0CC"),
		"text_dim": Color("#999080"),
		"accent": Color("#D8C9A8"),
		"button": Color("#333333"),
	},
	"neon": {
		"bg": Color("#0A0612"),
		"cell": Color("#15102A"),
		"cell_hover": Color("#241A40"),
		"piece_light": Color("#FF66CC"),
		"piece_dark": Color("#8A44FF"),
		"highlight": Color("#FFB3E6"),
		"victory": Color("#FFE94A"),
		"text": Color("#F5E8FF"),
		"text_dim": Color("#A088C8"),
		"accent": Color("#FF66CC"),
		"button": Color("#241A40"),
	},
	"minimal": {
		"bg": Color("#E8E2D5"),
		"cell": Color("#D6CDB8"),
		"cell_hover": Color("#C8BFA5"),
		"piece_light": Color("#F2EDDE"),
		"piece_dark": Color("#3A3530"),
		"highlight": Color("#A89B7A"),
		"victory": Color("#8C6B2E"),
		"text": Color("#2A2520"),
		"text_dim": Color("#6E665A"),
		"accent": Color("#3A3530"),
		"button": Color("#C8BFA5"),
	},
}

func palette() -> Dictionary:
	return THEMES.get(GameState.theme_name, THEMES["forest"])

func get_color(key: String) -> Color:
	var p: Dictionary = palette()
	return p.get(key, Color.MAGENTA)

func set_theme(name: String) -> void:
	if not THEMES.has(name):
		return
	GameState.theme_name = name
	GameState.save_settings()
	theme_changed.emit()
