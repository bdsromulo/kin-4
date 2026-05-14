extends Node

const DIFFICULTY_EASY := 2
const DIFFICULTY_MEDIUM := 4
const DIFFICULTY_HARD := 6

const SETTINGS_PATH := "user://settings.cfg"

var theme_name: String = "forest"
var bot_depth: int = DIFFICULTY_MEDIUM
var sound_enabled: bool = true
var music_enabled: bool = true

var last_result: String = ""
var winning_line: Array = []
var last_mode: String = "bot"

func _ready() -> void:
	_load_settings()

func save_settings() -> void:
	var cfg := ConfigFile.new()
	cfg.set_value("ui", "theme", theme_name)
	cfg.set_value("bot", "depth", bot_depth)
	cfg.set_value("audio", "sound", sound_enabled)
	cfg.set_value("audio", "music", music_enabled)
	cfg.save(SETTINGS_PATH)

func _load_settings() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SETTINGS_PATH) != OK:
		return
	theme_name = cfg.get_value("ui", "theme", "forest")
	bot_depth = cfg.get_value("bot", "depth", DIFFICULTY_MEDIUM)
	sound_enabled = cfg.get_value("audio", "sound", true)
	music_enabled = cfg.get_value("audio", "music", true)

func difficulty_label() -> String:
	match bot_depth:
		DIFFICULTY_EASY: return "Fácil"
		DIFFICULTY_MEDIUM: return "Médio"
		DIFFICULTY_HARD: return "Difícil"
		_: return "Médio"
