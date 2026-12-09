extends Control

const GAME_DATA := preload("res://scripts/game_data.gd")

@onready var cards_hbox: HBoxContainer = $Center/MainVBox/CardsHBox
@onready var name_input: LineEdit = $Center/MainVBox/BottomControls/NameInput
@onready var start_btn: Button = $Center/MainVBox/BottomControls/StartBtn

var selected_id: String = "knight"
var card_panels: Dictionary = {}


func _ready() -> void:
	_build_cards()
	_select_character("knight")
	start_btn.pressed.connect(_on_start_pressed)


func _build_cards() -> void:
	var order: Array[String] = ["knight", "thief", "anomaly", "paladin"]
	for char_id in order:
		var cfg: Dictionary = GAME_DATA.CHARACTERS[char_id]
		var panel := PanelContainer.new()
		panel.custom_minimum_size = Vector2(225, 340)

		var margin := MarginContainer.new()
		margin.add_theme_constant_override("margin_left", 14)
		margin.add_theme_constant_override("margin_top", 14)
		margin.add_theme_constant_override("margin_right", 14)
		margin.add_theme_constant_override("margin_bottom", 14)
		panel.add_child(margin)

		var vbox := VBoxContainer.new()
		vbox.add_theme_constant_override("separation", 10)
		margin.add_child(vbox)

		var title := Label.new()
		title.text = cfg["name"]
		title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		title.add_theme_font_size_override("font_size", 20)
		title.add_theme_color_override("font_color", Color(1.0, 0.9, 0.45))
		vbox.add_child(title)

		var preview_box := Control.new()
		preview_box.custom_minimum_size = Vector2(210, 125)
		vbox.add_child(preview_box)

		var sprite := AnimatedSprite2D.new()
		sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		sprite.position = Vector2(100, 64)
		sprite.scale = Vector2.ONE * (4.2 * GAME_DATA.get_character_scale(char_id))
		sprite.sprite_frames = GAME_DATA.build_character_frames(char_id)
		sprite.play("idle")
		preview_box.add_child(sprite)

		var role_lbl := Label.new()
		role_lbl.text = cfg["role"]
		role_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		role_lbl.add_theme_font_size_override("font_size", 12)
		role_lbl.add_theme_color_override("font_color", Color(0.75, 0.88, 1.0))
		vbox.add_child(role_lbl)

		var stats_lbl := Label.new()
		stats_lbl.text = "HP: %d  |  KI: %d\nSức đánh: %d  |  Giáp: %d\nTốc độ: %d" % [
			cfg["hp"], cfg["mp"], cfg["atk"], cfg["def"], int(cfg["speed"])
		]
		stats_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		stats_lbl.add_theme_font_size_override("font_size", 13)
		vbox.add_child(stats_lbl)

		var pick_btn := Button.new()
		pick_btn.text = "Chọn nhân vật này"
		var cid: String = char_id
		pick_btn.pressed.connect(func(): _select_character(cid))
		vbox.add_child(pick_btn)

		cards_hbox.add_child(panel)
		card_panels[char_id] = panel


func _select_character(char_id: String) -> void:
	selected_id = char_id
	for cid in card_panels:
		var panel: PanelContainer = card_panels[cid]
		var style := StyleBoxFlat.new()
		style.bg_color = Color(0.14, 0.18, 0.27, 1.0)
		style.corner_radius_top_left = 8
		style.corner_radius_top_right = 8
		style.corner_radius_bottom_left = 8
		style.corner_radius_bottom_right = 8
		if cid == selected_id:
			style.border_width_left = 3
			style.border_width_top = 3
			style.border_width_right = 3
			style.border_width_bottom = 3
			style.border_color = Color(1.0, 0.82, 0.25, 1.0)
		else:
			style.border_width_left = 1
			style.border_width_top = 1
			style.border_width_right = 1
			style.border_width_bottom = 1
			style.border_color = Color(0.3, 0.36, 0.48, 1.0)
		panel.add_theme_stylebox_override("panel", style)


func _on_start_pressed() -> void:
	GAME_DATA.selected_character_id = selected_id
	var chosen_name: String = name_input.text.strip_edges()
	if chosen_name == "":
		chosen_name = GAME_DATA.CHARACTERS[selected_id]["name"]
	GAME_DATA.player_name = chosen_name
	get_tree().change_scene_to_file("res://scenes/main.tscn")
