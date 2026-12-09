# save_data.gd - AutoLoad singleton for persistent save/load
extends Node

const SAVE_PATH := "user://save.cfg"

var last_map: String = "map_home"
var last_spawn_x: float = 300.0


func save_game(map_id: String, spawn_x: float) -> void:
	last_map = map_id
	last_spawn_x = spawn_x
	var cfg := ConfigFile.new()
	cfg.set_value("game", "map", map_id)
	cfg.set_value("game", "spawn_x", spawn_x)
	cfg.save(SAVE_PATH)


func load_game() -> void:
	var cfg := ConfigFile.new()
	if cfg.load(SAVE_PATH) == OK:
		last_map = cfg.get_value("game", "map", "map_home")
		last_spawn_x = float(cfg.get_value("game", "spawn_x", 300.0))
	else:
		last_map = "map_home"
		last_spawn_x = 300.0