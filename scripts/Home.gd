extends Control

func _ready() -> void:
	_apply_theme()
	ThemeManager.theme_changed.connect(_apply_theme)
	$VBox/PlayBot.pressed.connect(_on_play_bot)
	$VBox/PlayLocal.pressed.connect(_on_play_local)
	$VBox/SettingsBtn.pressed.connect(_on_settings)

func _apply_theme() -> void:
	var bg := ColorRect.new() if not has_node("BG") else $BG
	if not has_node("BG"):
		bg.name = "BG"
		bg.anchor_right = 1.0
		bg.anchor_bottom = 1.0
		bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(bg)
		move_child(bg, 0)
	bg.color = ThemeManager.get_color("bg")
	$VBox/Logo.add_theme_color_override("font_color", ThemeManager.get_color("accent"))
	$VBox/Subtitle.add_theme_color_override("font_color", ThemeManager.get_color("text_dim"))
	for b in [$VBox/PlayBot, $VBox/PlayLocal, $VBox/SettingsBtn]:
		_style_button(b)

func _style_button(btn: Button) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = ThemeManager.get_color("button")
	sb.corner_radius_top_left = 12
	sb.corner_radius_top_right = 12
	sb.corner_radius_bottom_left = 12
	sb.corner_radius_bottom_right = 12
	sb.content_margin_left = 24
	sb.content_margin_right = 24
	sb.content_margin_top = 18
	sb.content_margin_bottom = 18
	btn.add_theme_stylebox_override("normal", sb)
	var sb_hover := sb.duplicate() as StyleBoxFlat
	sb_hover.bg_color = ThemeManager.get_color("cell_hover")
	btn.add_theme_stylebox_override("hover", sb_hover)
	var sb_pressed := sb.duplicate() as StyleBoxFlat
	sb_pressed.bg_color = ThemeManager.get_color("highlight")
	btn.add_theme_stylebox_override("pressed", sb_pressed)
	btn.add_theme_color_override("font_color", ThemeManager.get_color("text"))
	btn.add_theme_font_size_override("font_size", 22)

func _on_play_bot() -> void:
	GameState.last_mode = "bot"
	get_tree().change_scene_to_file("res://scenes/Game.tscn")

func _on_play_local() -> void:
	GameState.last_mode = "local"
	get_tree().change_scene_to_file("res://scenes/Game.tscn")

func _on_settings() -> void:
	get_tree().change_scene_to_file("res://scenes/Settings.tscn")
