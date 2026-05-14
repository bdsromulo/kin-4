extends Control

func _ready() -> void:
	_apply_theme()
	ThemeManager.theme_changed.connect(_apply_theme)
	$VBox/Back.pressed.connect(_on_back)
	for theme_name in ThemeManager.THEMES.keys():
		var btn: Button = $VBox/Themes.get_node(theme_name.capitalize())
		btn.pressed.connect(_on_theme_selected.bind(theme_name))
	$VBox/Difficulty/Easy.pressed.connect(_set_difficulty.bind(GameState.DIFFICULTY_EASY))
	$VBox/Difficulty/Medium.pressed.connect(_set_difficulty.bind(GameState.DIFFICULTY_MEDIUM))
	$VBox/Difficulty/Hard.pressed.connect(_set_difficulty.bind(GameState.DIFFICULTY_HARD))
	$VBox/Audio/SoundToggle.button_pressed = GameState.sound_enabled
	$VBox/Audio/MusicToggle.button_pressed = GameState.music_enabled
	$VBox/Audio/SoundToggle.toggled.connect(func(v): GameState.sound_enabled = v; GameState.save_settings())
	$VBox/Audio/MusicToggle.toggled.connect(func(v): GameState.music_enabled = v; GameState.save_settings())
	_refresh_diff_buttons()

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
	$VBox/Title.add_theme_color_override("font_color", ThemeManager.get_color("accent"))
	for label_name in ["ThemesLabel", "DifficultyLabel", "AudioLabel"]:
		$VBox.get_node(label_name).add_theme_color_override("font_color", ThemeManager.get_color("text_dim"))
	for child in $VBox/Themes.get_children():
		_style_btn(child)
	for child in $VBox/Difficulty.get_children():
		_style_btn(child)
	_style_btn($VBox/Back)
	$VBox/Audio/SoundLabel.add_theme_color_override("font_color", ThemeManager.get_color("text"))
	$VBox/Audio/MusicLabel.add_theme_color_override("font_color", ThemeManager.get_color("text"))

func _style_btn(btn: Button) -> void:
	var sb := StyleBoxFlat.new()
	sb.bg_color = ThemeManager.get_color("button")
	sb.corner_radius_top_left = 10
	sb.corner_radius_top_right = 10
	sb.corner_radius_bottom_left = 10
	sb.corner_radius_bottom_right = 10
	sb.content_margin_left = 14
	sb.content_margin_right = 14
	sb.content_margin_top = 12
	sb.content_margin_bottom = 12
	btn.add_theme_stylebox_override("normal", sb)
	var hov := sb.duplicate() as StyleBoxFlat
	hov.bg_color = ThemeManager.get_color("cell_hover")
	btn.add_theme_stylebox_override("hover", hov)
	btn.add_theme_color_override("font_color", ThemeManager.get_color("text"))

func _on_theme_selected(name: String) -> void:
	ThemeManager.set_theme(name)
	_apply_theme()

func _set_difficulty(d: int) -> void:
	GameState.bot_depth = d
	GameState.save_settings()
	_refresh_diff_buttons()

func _refresh_diff_buttons() -> void:
	var map := {
		GameState.DIFFICULTY_EASY: $VBox/Difficulty/Easy,
		GameState.DIFFICULTY_MEDIUM: $VBox/Difficulty/Medium,
		GameState.DIFFICULTY_HARD: $VBox/Difficulty/Hard,
	}
	for k in map.keys():
		var btn: Button = map[k]
		var sb := btn.get_theme_stylebox("normal") as StyleBoxFlat
		if sb:
			sb = sb.duplicate() as StyleBoxFlat
			sb.bg_color = ThemeManager.get_color("highlight") if k == GameState.bot_depth else ThemeManager.get_color("button")
			btn.add_theme_stylebox_override("normal", sb)

func _on_back() -> void:
	get_tree().change_scene_to_file("res://scenes/Home.tscn")
