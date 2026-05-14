extends Control

func _ready() -> void:
	_apply_theme()
	ThemeManager.theme_changed.connect(_apply_theme)
	$VBox/Result.text = GameState.last_result
	$VBox/Buttons/PlayAgain.pressed.connect(_on_again)
	$VBox/Buttons/Home.pressed.connect(_on_home)

func _apply_theme() -> void:
	if not has_node("BG"):
		var bg := ColorRect.new()
		bg.name = "BG"
		bg.anchor_right = 1.0
		bg.anchor_bottom = 1.0
		bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(bg)
		move_child(bg, 0)
	($BG as ColorRect).color = ThemeManager.get_color("bg")
	$VBox/Result.add_theme_color_override("font_color", ThemeManager.get_color("victory"))
	for b in [$VBox/Buttons/PlayAgain, $VBox/Buttons/Home]:
		var sb := StyleBoxFlat.new()
		sb.bg_color = ThemeManager.get_color("button")
		sb.corner_radius_top_left = 12
		sb.corner_radius_top_right = 12
		sb.corner_radius_bottom_left = 12
		sb.corner_radius_bottom_right = 12
		sb.content_margin_left = 20
		sb.content_margin_right = 20
		sb.content_margin_top = 14
		sb.content_margin_bottom = 14
		b.add_theme_stylebox_override("normal", sb)
		b.add_theme_color_override("font_color", ThemeManager.get_color("text"))

func _on_again() -> void:
	get_tree().change_scene_to_file("res://scenes/Game.tscn")

func _on_home() -> void:
	get_tree().change_scene_to_file("res://scenes/Home.tscn")
