extends Node2D

const ENEMY_SCENE := preload("res://scenes/enemy.tscn")
const OTHER_PLAYER_SCENE := preload("res://scenes/other_player.tscn")
const DROP_SCENE := preload("res://scenes/item_drop.tscn")
const FLOATING_TEXT_SCENE := preload("res://scenes/floating_text.tscn")
const GAME_DATA := preload("res://scripts/game_data.gd")

const MAP_ORDER := [
	"map_home", "map_yard",
	"map_1", "map_2", "map_3", "map_4", "map_5", "map_6",
	"map_7", "map_8", "map_9", "map_10", "map_11", "map_12",
]

const MAP_CONFIG := {
	"map_home": {
		"name": "Nhà Của Bạn",
		"scene": preload("res://scenes/maps/map_home.tscn"),
		"max_enemies": 0,
		"enemy_kinds": [],
		"spawn_points": [],
		"enemy_hp": 1,
		"enemy_atk": 0,
		"enemy_exp": 0,
		"enemy_gold": 0,
		"enemy_speed": 0.0,
		"enemy_tint": Color.WHITE,
		"is_home": true,
	},
	"map_yard": {
		"name": "Sân Tập Trước Nhà",
		"scene": preload("res://scenes/maps/map_yard.tscn"),
		"max_enemies": 5,
		"enemy_kinds": ["dummy"],
		"spawn_points": [
			Vector2(820.0, 595.0),
			Vector2(1080.0, 595.0),
			Vector2(1340.0, 595.0),
			Vector2(1600.0, 595.0),
			Vector2(1860.0, 595.0),
		],
		"enemy_hp": 50,
		"enemy_atk": 0,
		"enemy_exp": 25,
		"enemy_gold": 15,
		"enemy_speed": 0.0,
		"enemy_tint": Color.WHITE,
	},
	"map_1": {
		"name": "Làng Khởi Đầu",
		"scene": preload("res://scenes/maps/map_1.tscn"),
		"max_enemies": 6,
		"enemy_kinds": ["goblin", "mushroom"],
		"spawn_points": [
			Vector2(700.0, 595.0),
			Vector2(1050.0, 595.0),
			Vector2(1500.0, 595.0),
			Vector2(1820.0, 595.0),
			Vector2(720.0, 445.0),
			Vector2(1240.0, 385.0),
		],
		"enemy_hp": 80,
		"enemy_atk": 12,
		"enemy_exp": 35,
		"enemy_gold": 18,
		"enemy_speed": 105.0,
		"enemy_tint": Color.WHITE,
	},
	"map_2": {
		"name": "Hang Bóng Tối",
		"scene": preload("res://scenes/maps/map_2.tscn"),
		"max_enemies": 7,
		"enemy_kinds": ["skeleton", "flying_eye", "ghosty"],
		"spawn_points": [
			Vector2(560.0, 595.0),
			Vector2(980.0, 595.0),
			Vector2(1420.0, 595.0),
			Vector2(1850.0, 595.0),
			Vector2(620.0, 455.0),
			Vector2(1100.0, 375.0),
			Vector2(1580.0, 280.0),
		],
		"enemy_hp": 160,
		"enemy_atk": 22,
		"enemy_exp": 80,
		"enemy_gold": 42,
		"enemy_speed": 130.0,
		"enemy_tint": Color.WHITE,
	},
	"map_3": {
		"name": "Rừng Xanh Cổ Thụ",
		"scene": preload("res://scenes/maps/map_3.tscn"),
		"max_enemies": 7,
		"enemy_kinds": ["goblin", "mushroom"],
		"spawn_points": [
			Vector2(520.0, 595.0),
			Vector2(900.0, 595.0),
			Vector2(1320.0, 595.0),
			Vector2(1760.0, 595.0),
			Vector2(540.0, 455.0),
			Vector2(1080.0, 365.0),
			Vector2(1620.0, 425.0),
		],
		"enemy_hp": 240,
		"enemy_atk": 28,
		"enemy_exp": 130,
		"enemy_gold": 65,
		"enemy_speed": 135.0,
		"enemy_tint": Color.WHITE,
	},
	"map_4": {
		"name": "Thung Lũng Nấm",
		"scene": preload("res://scenes/maps/map_4.tscn"),
		"max_enemies": 7,
		"enemy_kinds": ["mushroom", "flying_eye"],
		"spawn_points": [
			Vector2(560.0, 595.0),
			Vector2(960.0, 595.0),
			Vector2(1380.0, 595.0),
			Vector2(1800.0, 595.0),
			Vector2(680.0, 435.0),
			Vector2(1160.0, 335.0),
			Vector2(1560.0, 270.0),
		],
		"enemy_hp": 340,
		"enemy_atk": 35,
		"enemy_exp": 190,
		"enemy_gold": 90,
		"enemy_speed": 140.0,
		"enemy_tint": Color.WHITE,
	},
	"map_5": {
		"name": "Bìa Rừng Hoàng Hôn",
		"scene": preload("res://scenes/maps/map_5.tscn"),
		"max_enemies": 7,
		"enemy_kinds": ["goblin", "skeleton"],
		"spawn_points": [
			Vector2(540.0, 595.0),
			Vector2(920.0, 595.0),
			Vector2(1340.0, 595.0),
			Vector2(1780.0, 595.0),
			Vector2(580.0, 445.0),
			Vector2(980.0, 375.0),
			Vector2(1480.0, 315.0),
		],
		"enemy_hp": 460,
		"enemy_atk": 44,
		"enemy_exp": 260,
		"enemy_gold": 120,
		"enemy_speed": 145.0,
		"enemy_tint": Color.WHITE,
	},
	"map_6": {
		"name": "Rừng Sương Mù",
		"scene": preload("res://scenes/maps/map_6.tscn"),
		"max_enemies": 7,
		"enemy_kinds": ["ghosty", "skeleton"],
		"spawn_points": [
			Vector2(560.0, 595.0),
			Vector2(940.0, 595.0),
			Vector2(1360.0, 595.0),
			Vector2(1790.0, 595.0),
			Vector2(640.0, 415.0),
			Vector2(1120.0, 355.0),
			Vector2(1640.0, 435.0),
		],
		"enemy_hp": 600,
		"enemy_atk": 54,
		"enemy_exp": 350,
		"enemy_gold": 160,
		"enemy_speed": 150.0,
		"enemy_tint": Color.WHITE,
	},
	"map_7": {
		"name": "Đầm Lầy Tăm Tối",
		"scene": preload("res://scenes/maps/map_7.tscn"),
		"max_enemies": 8,
		"enemy_kinds": ["flying_eye", "ghosty"],
		"spawn_points": [
			Vector2(520.0, 595.0),
			Vector2(880.0, 595.0),
			Vector2(1260.0, 595.0),
			Vector2(1660.0, 595.0),
			Vector2(720.0, 455.0),
			Vector2(1200.0, 365.0),
			Vector2(1680.0, 415.0),
			Vector2(1420.0, 270.0),
		],
		"enemy_hp": 780,
		"enemy_atk": 66,
		"enemy_exp": 460,
		"enemy_gold": 210,
		"enemy_speed": 155.0,
		"enemy_tint": Color.WHITE,
	},
	"map_8": {
		"name": "Đồng Bằng Hoang Dã",
		"scene": preload("res://scenes/maps/map_8.tscn"),
		"max_enemies": 8,
		"enemy_kinds": ["goblin", "skeleton"],
		"spawn_points": [
			Vector2(540.0, 595.0),
			Vector2(900.0, 595.0),
			Vector2(1280.0, 595.0),
			Vector2(1680.0, 595.0),
			Vector2(1900.0, 595.0),
			Vector2(560.0, 425.0),
			Vector2(1040.0, 345.0),
			Vector2(1540.0, 435.0),
		],
		"enemy_hp": 980,
		"enemy_atk": 80,
		"enemy_exp": 600,
		"enemy_gold": 270,
		"enemy_speed": 160.0,
		"enemy_tint": Color.WHITE,
	},
	"map_9": {
		"name": "Thành Cổ Ánh Trăng",
		"scene": preload("res://scenes/maps/map_9.tscn"),
		"max_enemies": 8,
		"enemy_kinds": ["skeleton", "ghosty"],
		"spawn_points": [
			Vector2(520.0, 595.0),
			Vector2(880.0, 595.0),
			Vector2(1280.0, 595.0),
			Vector2(1680.0, 595.0),
			Vector2(1880.0, 595.0),
			Vector2(620.0, 435.0),
			Vector2(1100.0, 335.0),
			Vector2(1600.0, 405.0),
		],
		"enemy_hp": 1250,
		"enemy_atk": 96,
		"enemy_exp": 780,
		"enemy_gold": 340,
		"enemy_speed": 165.0,
		"enemy_tint": Color.WHITE,
	},
	"map_10": {
		"name": "Đồi Gió Hú",
		"scene": preload("res://scenes/maps/map_10.tscn"),
		"max_enemies": 8,
		"enemy_kinds": ["flying_eye", "goblin"],
		"spawn_points": [
			Vector2(520.0, 595.0),
			Vector2(900.0, 595.0),
			Vector2(1300.0, 595.0),
			Vector2(1720.0, 595.0),
			Vector2(660.0, 445.0),
			Vector2(1140.0, 375.0),
			Vector2(1580.0, 305.0),
			Vector2(950.0, 260.0),
		],
		"enemy_hp": 1550,
		"enemy_atk": 115,
		"enemy_exp": 980,
		"enemy_gold": 430,
		"enemy_speed": 170.0,
		"enemy_tint": Color.WHITE,
	},
	"map_11": {
		"name": "Pháo Đài Đá",
		"scene": preload("res://scenes/maps/map_11.tscn"),
		"max_enemies": 8,
		"enemy_kinds": ["skeleton", "flying_eye"],
		"spawn_points": [
			Vector2(540.0, 595.0),
			Vector2(920.0, 595.0),
			Vector2(1320.0, 595.0),
			Vector2(1740.0, 595.0),
			Vector2(580.0, 425.0),
			Vector2(1060.0, 345.0),
			Vector2(1560.0, 425.0),
			Vector2(1320.0, 270.0),
		],
		"enemy_hp": 1950,
		"enemy_atk": 138,
		"enemy_exp": 1250,
		"enemy_gold": 540,
		"enemy_speed": 175.0,
		"enemy_tint": Color.WHITE,
	},
	"map_12": {
		"name": "Đỉnh Tháp Sao Đêm",
		"scene": preload("res://scenes/maps/map_12.tscn"),
		"max_enemies": 9,
		"enemy_kinds": ["ghosty", "skeleton", "flying_eye"],
		"spawn_points": [
			Vector2(500.0, 595.0),
			Vector2(860.0, 595.0),
			Vector2(1220.0, 595.0),
			Vector2(1580.0, 595.0),
			Vector2(1880.0, 595.0),
			Vector2(600.0, 415.0),
			Vector2(1100.0, 315.0),
			Vector2(1620.0, 415.0),
			Vector2(1360.0, 255.0),
		],
		"enemy_hp": 2500,
		"enemy_atk": 165,
		"enemy_exp": 1600,
		"enemy_gold": 700,
		"enemy_speed": 185.0,
		"enemy_tint": Color.WHITE,
	},
}

@onready var map_root: Node2D = $MapRoot
@onready var enemies_root: Node2D = $Enemies
@onready var other_players_root: Node2D = $OtherPlayers
@onready var drops_root: Node2D = $Drops
@onready var player: CharacterBody2D = $Player

@onready var info_label: Label = $HUD/TopLeftPanel/Margin/HBox/VBox/InfoLabel
@onready var hp_bar: ProgressBar = $HUD/TopLeftPanel/Margin/HBox/VBox/HPBar
@onready var hp_label: Label = $HUD/TopLeftPanel/Margin/HBox/VBox/HPBar/HPLabel
@onready var mp_bar: ProgressBar = $HUD/TopLeftPanel/Margin/HBox/VBox/MPBar
@onready var mp_label: Label = $HUD/TopLeftPanel/Margin/HBox/VBox/MPBar/MPLabel
@onready var exp_bar: ProgressBar = $HUD/TopLeftPanel/Margin/HBox/VBox/EXPBar
@onready var exp_label: Label = $HUD/TopLeftPanel/Margin/HBox/VBox/EXPBar/EXPLabel
@onready var map_label: Label = $HUD/MapBanner/MapLabel
@onready var target_pointer: Label = $TargetPointer
@onready var target_banner: Button = $HUD/TargetBanner

@onready var quest_desc_label: Label = $HUD/QuestPanel/Margin/VBox/QuestDesc
@onready var inventory_panel: PanelContainer = $HUD/InventoryPanel
@onready var inv_avatar_anchor: Control = $HUD/InventoryPanel/Margin/VBox/Header/AvatarFrame/AvatarAnchor
@onready var inv_header_stats: Label = $HUD/InventoryPanel/Margin/VBox/Header/HeaderStats
@onready var inv_preview_anchor: Control = $HUD/InventoryPanel/Margin/VBox/EquipStage/CenterStage/PreviewBox/PreviewAnchor
@onready var inv_bonus_label: Label = $HUD/InventoryPanel/Margin/VBox/EquipStage/CenterStage/BonusLabel
@onready var inventory_grid: GridContainer = $HUD/InventoryPanel/Margin/VBox/Scroll/ItemGrid
@onready var inv_gold_label: Label = $HUD/InventoryPanel/Margin/VBox/FooterBar/GoldLabel
@onready var btn_equip_weapon: Button = $HUD/InventoryPanel/Margin/VBox/EquipStage/LeftSlots/BtnEquipWeapon
@onready var btn_equip_armor: Button = $HUD/InventoryPanel/Margin/VBox/EquipStage/LeftSlots/BtnEquipArmor
@onready var btn_equip_skin: Button = $HUD/InventoryPanel/Margin/VBox/EquipStage/RightSlots/BtnSlotSkin
@onready var btn_equip_ring: Button = $HUD/InventoryPanel/Margin/VBox/EquipStage/RightSlots/BtnSlotRadar
@onready var inv_detail_name: Label = $HUD/InventoryPanel/Margin/VBox/DetailBox/Margin/HBox/TextVBox/DetailName
@onready var inv_detail_desc: Label = $HUD/InventoryPanel/Margin/VBox/DetailBox/Margin/HBox/TextVBox/DetailDesc
@onready var inv_use_btn: Button = $HUD/InventoryPanel/Margin/VBox/DetailBox/Margin/HBox/UseBtn
@onready var flag_panel: PanelContainer = $HUD/FlagPanel
@onready var flag_list: VBoxContainer = $HUD/FlagPanel/Margin/VBox/FlagList
@onready var player_interact_panel: PanelContainer = $HUD/PlayerInteractPanel
@onready var interact_info_label: Label = $HUD/PlayerInteractPanel/Margin/VBox/InfoLabel
@onready var character_panel: PanelContainer = $HUD/CharacterPanel
@onready var char_stats_label: Label = $HUD/CharacterPanel/Margin/VBox/StatsLabel
@onready var stat_upgrade_box: VBoxContainer = $HUD/CharacterPanel/Margin/VBox/StatUpgradeBox
@onready var char_equip_label: Label = $HUD/CharacterPanel/Margin/VBox/EquipLabel
@onready var btn_up_weapon: Button = $HUD/CharacterPanel/Margin/VBox/EquipUpgradeBox/BtnUpWeapon
@onready var btn_up_armor: Button = $HUD/CharacterPanel/Margin/VBox/EquipUpgradeBox/BtnUpArmor
@onready var btn_pk_flag: Button = $HUD/BtnPKFlag
@onready var trade_panel: PanelContainer = $HUD/TradePanel
@onready var trade_info: Label = $HUD/TradePanel/Margin/VBox/TradeInfo

@onready var npc_dialog_panel: PanelContainer = $HUD/NPCDialogPanel
@onready var npc_dialog_text: Label = $HUD/NPCDialogPanel/Margin/VBox/DialogText
@onready var npc_action_btn: Button = $HUD/NPCDialogPanel/Margin/VBox/Buttons/ActionBtn
@onready var left_drawer_panel: PanelContainer = $HUD/LeftDrawerPanel
@onready var quest_panel: PanelContainer = $HUD/QuestPanel
@onready var map_panel: PanelContainer = $HUD/MapPanel
@onready var settings_panel: PanelContainer = $HUD/SettingsPanel
@onready var mobile_controls: Control = $HUD/MobileControls
@onready var game_over_panel: Control = $HUD/GameOverPanel

const INVENTORY_CAPACITY: int = 25

const SHOP_ITEMS := [
	"hp_potion", "mp_potion", "senzu_bean", "upgrade_stone",
	"iron_blade", "dragon_sword", "leather_armor", "gold_armor",
	"power_ring", "angel_wings",
]

const PK_FLAGS := [
	{"name": "Hòa bình (Tắt cờ)", "color": Color(0.9, 0.9, 0.9)},
	{"name": "Cờ Đỏ", "color": Color(0.95, 0.25, 0.25)},
	{"name": "Cờ Xanh dương", "color": Color(0.25, 0.6, 1.0)},
	{"name": "Cờ Xanh lá", "color": Color(0.25, 0.85, 0.4)},
	{"name": "Cờ Vàng", "color": Color(0.98, 0.82, 0.2)},
	{"name": "Cờ Tím", "color": Color(0.75, 0.35, 0.95)},
	{"name": "Cờ Đen", "color": Color(0.25, 0.25, 0.3)},
]

const SAVE_PATH := "user://save_data.json"
const MAX_ZONES: int = 5
const MAX_HERBS: int = 5
const HERB_GROW_SEC: float = 30.0

var current_map_id: String = "map_home"
var current_zone: int = 1
var home_chicken_eaten: bool = false
var herb_ready_count: int = 2
var herb_timer: float = 0.0
var is_loading_save: bool = false

var current_npc: Area2D = null
var current_quest_index: int = 0
var quest_active: bool = false
var quest_progress: int = 0
var selected_inv_index: int = -1
var selected_other_player: Node2D = null

var zone_panel: PanelContainer = null
var zone_list_vbox: VBoxContainer = null
var chest_panel: PanelContainer = null
var chest_info_label: Label = null
var chest_grid_vbox: VBoxContainer = null
var chest_bag_vbox: VBoxContainer = null
var btn_mob_interact: Button = null
var nearby_interact_target: Node2D = null
var nearby_interact_kind: String = ""

var inv_sell_btn: Button = null
var inv_cap_label: Label = null
var clan_panel: PanelContainer = null
var clan_info_label: Label = null
var clan_members_label: Label = null
var clan_name_input: LineEdit = null
var clan_gift_btn: Button = null
var clan_gift_cooldown_until: int = 0
var shop_panel: PanelContainer = null
var shop_list_vbox: VBoxContainer = null
var blacksmith_panel: PanelContainer = null
var blacksmith_info_label: Label = null


func _ready() -> void:
	_setup_input_actions()
	_style_hud_bars()
	_style_nro_inventory()
	_build_extra_panels()
	_connect_ui_buttons()

	player.clan_members.clear()
	player.clan_members.append(
		{"name": GAME_DATA.player_name, "role": "Hội trưởng", "level": player.level, "power": player.power}
	)

	player.stats_changed.connect(_update_hud)
	player.inventory_changed.connect(_refresh_inventory_ui)
	player.died.connect(_on_player_died)
	player.spawn_floating_text.connect(_spawn_floating_text)

	var loaded := _load_game()
	if not loaded:
		_load_map("map_yard", 300.0, 1)
	_update_hud()
	_refresh_inventory_ui()
	_update_quest_ui()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_save_game()


func _load_map(map_id: String, spawn_x: float, zone: int = -1) -> void:
	var prev_map := current_map_id
	current_map_id = map_id
	if zone >= 1:
		current_zone = clampi(zone, 1, MAX_ZONES)
	if map_id == "map_home" and prev_map != "map_home":
		home_chicken_eaten = false

	var cfg: Dictionary = MAP_CONFIG[map_id]

	# Xóa map, quái, vật phẩm rơi cũ
	for child in map_root.get_children():
		child.queue_free()
	for child in enemies_root.get_children():
		child.queue_free()
	for child in other_players_root.get_children():
		child.queue_free()
	for child in drops_root.get_children():
		child.queue_free()

	current_npc = null
	npc_dialog_panel.visible = false
	trade_panel.visible = false
	flag_panel.visible = false
	player_interact_panel.visible = false
	if shop_panel != null:
		shop_panel.visible = false
	if blacksmith_panel != null:
		blacksmith_panel.visible = false
	if clan_panel != null:
		clan_panel.visible = false
	if chest_panel != null:
		chest_panel.visible = false
	if zone_panel != null:
		zone_panel.visible = false
	selected_other_player = null
	player.auto_target = null
	player.auto_action = ""
	player.focus_target = null
	player.focus_action = ""
	player.has_click_move = false

	var map_instance: Node2D = cfg["scene"].instantiate()
	map_root.add_child(map_instance)

	for child in map_instance.get_children():
		if child.is_in_group("npcs") and child.has_signal("interact_requested"):
			child.interact_requested.connect(_open_npc_dialog)
			if child.get("npc_role") == "elder":
				current_npc = child
		elif child.has_signal("home_interact"):
			child.home_interact.connect(_on_home_interact)
		elif child.has_signal("portal_activated"):
			child.portal_activated.connect(_on_portal_activated)

	player.global_position = Vector2(spawn_x, 580.0)
	player.velocity = Vector2.ZERO
	if cfg.get("is_home", false):
		map_label.text = "Map: %s (Riêng tư) ▾" % cfg["name"]
	else:
		map_label.text = "Map: %s (Khu %d) ▾" % [cfg["name"], current_zone]

	if not cfg.get("is_home", false):
		for i in int(cfg["max_enemies"]):
			_spawn_enemy_for_map(map_id, i)
		_spawn_other_player_for_map(map_id)

	_update_quest_ui()
	if not is_loading_save:
		_save_game()


func _on_portal_activated(target_map: String, spawn_x: float) -> void:
	_load_map(target_map, spawn_x)


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("restart"):
		get_tree().reload_current_scene()
	elif event.is_action_pressed("toggle_bag"):
		inventory_panel.visible = not inventory_panel.visible
	elif event.is_action_pressed("toggle_char"):
		character_panel.visible = not character_panel.visible
	elif event.is_action_pressed("switch_target"):
		player.cycle_focus_target()


func _process(delta: float) -> void:
	_update_target_pointer()
	_update_skill_cooldown_hud()
	_update_mobile_interact_button()
	if herb_ready_count < MAX_HERBS:
		herb_timer += delta
		if herb_timer >= HERB_GROW_SEC:
			herb_timer -= HERB_GROW_SEC
			herb_ready_count += 1


func _update_skill_cooldown_hud() -> void:
	var btn_atk: Button = $HUD/BottomBar/HBox/BtnAttack
	var btn_skl: Button = $HUD/BottomBar/HBox/BtnSkill
	var mob_atk: Button = $HUD/MobileControls/BtnMobAttack
	var mob_skl: Button = $HUD/MobileControls/BtnMobSkill

	if player.attack_cooldown > 0.01:
		btn_atk.text = "[J] Chém (%.2fs)" % player.attack_cooldown
		btn_atk.modulate = Color(0.7, 0.7, 0.75)
		mob_atk.text = "⚔\n%.2fs" % player.attack_cooldown
		mob_atk.modulate = Color(0.7, 0.7, 0.75)
	else:
		btn_atk.text = "[J] Chém"
		btn_atk.modulate = Color.WHITE
		mob_atk.text = "⚔\nChém"
		mob_atk.modulate = Color.WHITE

	if player.skill_cooldown > 0.01:
		btn_skl.text = "[K] Tuyệt kỹ (%.1fs)" % player.skill_cooldown
		btn_skl.modulate = Color(0.65, 0.75, 0.9)
		mob_skl.text = "⚡ %.1fs" % player.skill_cooldown
		mob_skl.modulate = Color(0.65, 0.75, 0.9)
	else:
		btn_skl.text = "[K] Tuyệt kỹ"
		btn_skl.modulate = Color.WHITE
		mob_skl.text = "⚡ Tuyệt kỹ"
		mob_skl.modulate = Color.WHITE


func _update_target_pointer() -> void:
	if not is_instance_valid(player.focus_target):
		player.focus_target = null
		player.focus_action = ""
		target_pointer.visible = false
		target_banner.visible = false
		return

	var tgt: Node2D = player.focus_target

	if (player.focus_action == "attack" or player.focus_action == "player") and tgt.hp <= 0:
		player.focus_target = null
		player.focus_action = ""
		target_pointer.visible = false
		target_banner.visible = false
		return

	var bob: float = sin(Time.get_ticks_msec() * 0.008) * 6.0
	target_pointer.visible = true
	target_pointer.global_position = tgt.global_position + Vector2(-16.0, -76.0 + bob)

	var dx: float = tgt.global_position.x - player.global_position.x
	var dir_arrow: String = "◄ " if dx < -32.0 else ("► " if dx > 32.0 else "● ")
	var dist_m: int = int(absf(dx) / 10.0)
	var label_str: String = ""
	if player.focus_action == "attack":
		label_str = "%s%s (HP: %d/%d) [%dm]" % [dir_arrow, tgt.display_name, tgt.hp, tgt.max_hp, dist_m]
	elif player.focus_action == "player":
		var mode_tag: String = "PK" if player.pk_enabled else "Giao dịch"
		label_str = "%s%s (HP: %d/%d) [%s - %dm]" % [dir_arrow, tgt.bot_name, tgt.hp, tgt.max_hp, mode_tag, dist_m]
	elif player.focus_action == "npc":
		label_str = "%s%s [NPC] [%dm]" % [dir_arrow, str(tgt.get("npc_name")), dist_m]
	elif player.focus_action == "home":
		label_str = "%s%s [%dm]" % [dir_arrow, str(tgt.get("title_text")), dist_m]
	elif "item_id" in tgt:
		var item_name: String = GAME_DATA.ITEMS.get(tgt.item_id, {}).get("name", "Vật phẩm")
		label_str = "%s%s [%dm]" % [dir_arrow, item_name, dist_m]
	else:
		label_str = "Mục tiêu [%dm]" % dist_m

	target_banner.visible = true
	target_banner.text = "🎯 " + label_str


func _setup_input_actions() -> void:
	var key_bindings := {
		"move_left": [KEY_A, KEY_LEFT],
		"move_right": [KEY_D, KEY_RIGHT],
		"move_down": [KEY_S, KEY_DOWN],
		"jump": [KEY_W, KEY_UP, KEY_SPACE],
		"attack": [KEY_J],
		"skill": [KEY_K],
		"quick_heal": [KEY_1],
		"interact": [KEY_E],
		"toggle_bag": [KEY_B],
		"toggle_char": [KEY_C],
		"switch_target": [KEY_TAB],
		"restart": [KEY_R],
	}
	for action in key_bindings:
		if not InputMap.has_action(action):
			InputMap.add_action(action)
		for key in key_bindings[action]:
			var ev := InputEventKey.new()
			ev.physical_keycode = key
			if not InputMap.action_has_event(action, ev):
				InputMap.action_add_event(action, ev)


func _connect_ui_buttons() -> void:
	$HUD/BottomBar/HBox/BtnAttack.pressed.connect(func(): player.trigger_focus_or_attack())
	$HUD/BottomBar/HBox/BtnSkill.pressed.connect(func(): player.perform_class_skill())
	target_banner.pressed.connect(func():
		if player.focus_target != null and is_instance_valid(player.focus_target):
			player.auto_target = player.focus_target
			player.auto_action = player.focus_action
			player.has_click_move = false
	)
	btn_pk_flag.pressed.connect(func():
		flag_panel.visible = not flag_panel.visible
	)
	$HUD/FlagPanel/Margin/VBox/Header/CloseBtn.pressed.connect(func(): flag_panel.visible = false)
	_build_flag_picker()

	$HUD/PlayerInteractPanel/Margin/VBox/Header/CloseBtn.pressed.connect(func(): player_interact_panel.visible = false)
	$HUD/PlayerInteractPanel/Margin/VBox/BtnInteractTrade.pressed.connect(func():
		player_interact_panel.visible = false
		if selected_other_player != null and is_instance_valid(selected_other_player):
			_open_trade_panel(selected_other_player)
	)
	$HUD/PlayerInteractPanel/Margin/VBox/BtnInteractPK.pressed.connect(func():
		player_interact_panel.visible = false
		if selected_other_player != null and is_instance_valid(selected_other_player):
			_select_pk_flag(1)
			player.auto_target = selected_other_player
			player.auto_action = "player"
			player.focus_target = selected_other_player
			player.focus_action = "player"
	)
	$HUD/PlayerInteractPanel/Margin/VBox/BtnInteractSocial.pressed.connect(func():
		player_interact_panel.visible = false
		if selected_other_player != null and is_instance_valid(selected_other_player):
			_spawn_floating_text(player.global_position + Vector2(0, -48), "Đã gửi lời mời kết bạn tới %s!" % selected_other_player.bot_name, Color(0.55, 0.95, 1.0))
	)
	$HUD/PlayerInteractPanel/Margin/VBox/BtnInteractClan.pressed.connect(func():
		player_interact_panel.visible = false
		if selected_other_player != null and is_instance_valid(selected_other_player):
			_invite_to_clan(selected_other_player)
	)

	$HUD/InventoryPanel/Margin/VBox/TabRow/TabQuest.pressed.connect(func():
		inventory_panel.visible = false
		quest_panel.visible = true
	)
	$HUD/InventoryPanel/Margin/VBox/TabRow/TabBag.pressed.connect(func():
		_refresh_inventory_ui()
	)
	$HUD/InventoryPanel/Margin/VBox/TabRow/TabSkill.pressed.connect(func():
		inventory_panel.visible = false
		character_panel.visible = true
	)
	$HUD/InventoryPanel/Margin/VBox/TabRow/TabClan.pressed.connect(func():
		inventory_panel.visible = false
		_refresh_clan_panel()
		clan_panel.visible = true
	)
	btn_equip_ring.pressed.connect(func(): player.unequip_slot("ring"))
	btn_equip_skin.pressed.connect(func(): player.unequip_slot("skin"))
	$HUD/InventoryPanel/Margin/VBox/TabRow/TabFunc.pressed.connect(func():
		inventory_panel.visible = false
		settings_panel.visible = true
	)
	btn_up_weapon.pressed.connect(func():
		var res: Dictionary = player.upgrade_equipment("weapon")
		_spawn_floating_text(player.global_position + Vector2(0, -64), res["msg"], Color(1.0, 0.9, 0.4) if res["ok"] else Color(1.0, 0.5, 0.4))
	)
	btn_up_armor.pressed.connect(func():
		var res: Dictionary = player.upgrade_equipment("armor")
		_spawn_floating_text(player.global_position + Vector2(0, -64), res["msg"], Color(1.0, 0.9, 0.4) if res["ok"] else Color(1.0, 0.5, 0.4))
	)
	$HUD/TradePanel/Margin/VBox/Header/CloseBtn.pressed.connect(func(): trade_panel.visible = false)
	$HUD/TradePanel/Margin/VBox/OfferRow/BtnOfferGold.pressed.connect(func():
		if player.gold >= 30:
			player.gold -= 30
			player.add_item("upgrade_stone", 1)
			player.stats_changed.emit()
			_spawn_floating_text(player.global_position + Vector2(0, -45), "Giao dịch: +1 Đá Nâng Cấp!", Color(0.55, 1.0, 0.8))
		else:
			_spawn_floating_text(player.global_position + Vector2(0, -45), "Không đủ 30 Vàng!", Color(1.0, 0.45, 0.4))
	)
	$HUD/TradePanel/Margin/VBox/OfferRow/BtnOfferPotion.pressed.connect(func():
		if player.consume_item_by_id("hp_potion", 1):
			player.add_gold(45)
			_spawn_floating_text(player.global_position + Vector2(0, -45), "Giao dịch: +45 Vàng!", Color(1.0, 0.9, 0.3))
		else:
			_spawn_floating_text(player.global_position + Vector2(0, -45), "Không có Bình HP!", Color(1.0, 0.45, 0.4))
	)
	$HUD/BottomBar/HBox/BtnHeal.pressed.connect(func(): player.use_item_by_id("hp_potion"))
	$HUD/BottomBar/HBox/BtnBag.pressed.connect(func(): inventory_panel.visible = not inventory_panel.visible)
	$HUD/BottomBar/HBox/BtnChar.pressed.connect(func(): character_panel.visible = not character_panel.visible)
	$HUD/InventoryPanel/Margin/VBox/Header/CloseBtn.pressed.connect(func(): inventory_panel.visible = false)
	inv_use_btn.pressed.connect(func():
		if selected_inv_index >= 0 and selected_inv_index < player.inventory.size():
			player.use_inventory_index(selected_inv_index)
	)
	btn_equip_weapon.pressed.connect(func(): player.unequip_slot("weapon"))
	btn_equip_armor.pressed.connect(func(): player.unequip_slot("armor"))
	$HUD/CharacterPanel/Margin/VBox/Header/CloseBtn.pressed.connect(func(): character_panel.visible = false)
	$HUD/NPCDialogPanel/Margin/VBox/Buttons/CloseBtn.pressed.connect(func(): npc_dialog_panel.visible = false)
	npc_action_btn.pressed.connect(_on_npc_action_pressed)

	# Menu mở bên trái kiểu NRO
	$HUD/LeftMenuBtn.pressed.connect(_toggle_left_drawer)
	$HUD/LeftDrawerPanel/Margin/VBox/BtnDrawerBag.pressed.connect(func():
		inventory_panel.visible = not inventory_panel.visible
		_close_left_drawer()
	)
	$HUD/LeftDrawerPanel/Margin/VBox/BtnDrawerChar.pressed.connect(func():
		character_panel.visible = not character_panel.visible
		_close_left_drawer()
	)
	$HUD/LeftDrawerPanel/Margin/VBox/BtnDrawerQuest.pressed.connect(func():
		quest_panel.visible = not quest_panel.visible
		_close_left_drawer()
	)
	$HUD/LeftDrawerPanel/Margin/VBox/BtnDrawerMap.pressed.connect(func():
		_refresh_map_panel()
		map_panel.visible = not map_panel.visible
		_close_left_drawer()
	)
	$HUD/LeftDrawerPanel/Margin/VBox/BtnDrawerSettings.pressed.connect(func():
		settings_panel.visible = not settings_panel.visible
		_close_left_drawer()
	)

	# Ấn vào tên map trên HUD để mở bảng chuyển map
	$HUD/MapBanner.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	$HUD/MapBanner.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT and ev.pressed:
			_refresh_map_panel()
			map_panel.visible = not map_panel.visible
			_close_left_drawer()
	)

	# Bản đồ & Cài đặt
	$HUD/MapPanel/Margin/VBox/Header/CloseBtn.pressed.connect(func(): map_panel.visible = false)
	_setup_map_panel_list()
	$HUD/SettingsPanel/Margin/VBox/Header/CloseBtn.pressed.connect(func(): settings_panel.visible = false)
	$HUD/SettingsPanel/Margin/VBox/ToggleMobileCheck.toggled.connect(func(on: bool):
		mobile_controls.visible = on
		if not on:
			player.mobile_dir_x = 0.0
			player.mobile_jump_held = false
	)
	$HUD/SettingsPanel/Margin/VBox/BtnReselectChar.pressed.connect(func():
		get_tree().change_scene_to_file("res://scenes/character_select.tscn")
	)
	$HUD/SettingsPanel/Margin/VBox/BtnRestartGame.pressed.connect(func():
		get_tree().reload_current_scene()
	)

	# Cần xoay tròn đa hướng kiểu Mobile NRO & các nút kỹ năng
	$HUD/MobileControls/VirtualJoystick.direction_changed.connect(_on_joystick_dir_changed)
	_bind_mobile_hold_button($HUD/MobileControls/BtnMobAttack,
		func(): player.trigger_focus_or_attack(),
		func(): pass
	)
	_bind_mobile_hold_button($HUD/MobileControls/BtnMobHeal,
		func(): player.use_item_by_id("hp_potion"),
		func(): pass
	)
	_bind_mobile_hold_button($HUD/MobileControls/BtnMobTarget,
		func(): player.cycle_focus_target(),
		func(): pass
	)
	_bind_mobile_hold_button($HUD/MobileControls/BtnMobSkill,
		func(): player.perform_class_skill(),
		func(): pass
	)


func _on_joystick_dir_changed(dir: Vector2) -> void:
	player.mobile_dir_x = dir.x if absf(dir.x) >= 0.15 else 0.0
	player.mobile_dir_y = dir.y if absf(dir.y) >= 0.2 else 0.0
	player.mobile_jump_held = (dir.y < -0.35)


func _bind_mobile_hold_button(btn: Button, on_press: Callable, on_release: Callable) -> void:
	btn.button_down.connect(func():
		btn.modulate = Color(0.7, 0.9, 1.0, 0.95)
		on_press.call()
	)
	btn.button_up.connect(func():
		btn.modulate = Color.WHITE
		on_release.call()
	)
	btn.mouse_exited.connect(func():
		if not btn.button_pressed:
			btn.modulate = Color.WHITE
			on_release.call()
	)


func _toggle_left_drawer() -> void:
	if left_drawer_panel.visible:
		_close_left_drawer()
	else:
		left_drawer_panel.visible = true
		left_drawer_panel.position.x = -180.0
		left_drawer_panel.modulate.a = 0.0
		var tw := create_tween().set_parallel(true)
		tw.tween_property(left_drawer_panel, "position:x", 14.0, 0.16).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(left_drawer_panel, "modulate:a", 1.0, 0.14)


func _close_left_drawer() -> void:
	if not left_drawer_panel.visible:
		return
	var tw := create_tween().set_parallel(true)
	tw.tween_property(left_drawer_panel, "position:x", -180.0, 0.12).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	tw.tween_property(left_drawer_panel, "modulate:a", 0.0, 0.12)
	tw.chain().tween_callback(func(): left_drawer_panel.visible = false)


var map_list_vbox: VBoxContainer = null


func _setup_map_panel_list() -> void:
	var vbox: VBoxContainer = $HUD/MapPanel/Margin/VBox
	for old_name in ["BtnMap1", "BtnMap2"]:
		if vbox.has_node(old_name):
			vbox.get_node(old_name).queue_free()

	map_panel.offset_top = 120.0
	map_panel.offset_bottom = 560.0
	var scroll := ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(320, 360)
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.add_child(scroll)

	map_list_vbox = VBoxContainer.new()
	map_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_list_vbox.add_theme_constant_override("separation", 6)
	scroll.add_child(map_list_vbox)


func _refresh_map_panel() -> void:
	if map_list_vbox == null:
		return
	for child in map_list_vbox.get_children():
		child.queue_free()

	var zone_btn := Button.new()
	zone_btn.text = "🔀 Đổi Khu (Hiện tại: Khu %d)" % current_zone if current_map_id != "map_home" else "🏠 Đang ở Nhà (Khu riêng)"
	zone_btn.disabled = (current_map_id == "map_home")
	zone_btn.focus_mode = Control.FOCUS_NONE
	zone_btn.pressed.connect(func():
		map_panel.visible = false
		_refresh_zone_panel()
		zone_panel.visible = true
	)
	map_list_vbox.add_child(zone_btn)

	for i in MAP_ORDER.size():
		var mid: String = MAP_ORDER[i]
		var cfg: Dictionary = MAP_CONFIG[mid]
		var btn := Button.new()
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.custom_minimum_size = Vector2(0, 32)
		var label_prefix: String = "🏠" if mid == "map_home" else "%d." % i
		if current_map_id == mid:
			btn.text = "%s %s (Đang ở đây)" % [label_prefix, cfg["name"]]
			btn.disabled = true
		else:
			btn.text = "%s %s (Dịch chuyển)" % [label_prefix, cfg["name"]]
			var target_id: String = mid
			var spawn_x: float = 360.0 if (target_id == "map_1" or target_id == "map_home") else 170.0
			btn.pressed.connect(func():
				map_panel.visible = false
				_load_map(target_id, spawn_x)
			)
		map_list_vbox.add_child(btn)


func _style_hud_bars() -> void:
	_set_bar_fill(hp_bar, Color(0.84, 0.22, 0.24))
	_set_bar_fill(mp_bar, Color(0.22, 0.52, 0.94))
	_set_bar_fill(exp_bar, Color(0.92, 0.74, 0.16))


func _set_bar_fill(bar: ProgressBar, color: Color) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = color
	style.corner_radius_top_left = 4
	style.corner_radius_top_right = 4
	style.corner_radius_bottom_left = 4
	style.corner_radius_bottom_right = 4
	bar.add_theme_stylebox_override("fill", style)


func _build_flag_picker() -> void:
	for child in flag_list.get_children():
		child.queue_free()
	for i in PK_FLAGS.size():
		var f: Dictionary = PK_FLAGS[i]
		var btn := Button.new()
		btn.focus_mode = Control.FOCUS_NONE
		btn.text = "⚑ %s" % f["name"]
		btn.add_theme_color_override("font_color", f["color"])
		var idx: int = i
		btn.pressed.connect(func():
			_select_pk_flag(idx)
			flag_panel.visible = false
		)
		flag_list.add_child(btn)


func _select_pk_flag(flag_idx: int) -> void:
	player.pk_flag_color = flag_idx
	player.pk_enabled = (flag_idx > 0)
	var f: Dictionary = PK_FLAGS[flag_idx]
	btn_pk_flag.text = "⚑ %s" % f["name"].replace(" (Tắt cờ)", "")
	btn_pk_flag.modulate = f["color"]
	_spawn_floating_text(player.global_position + Vector2(0, -48),
		"Đã bật %s (PK)!" % f["name"] if player.pk_enabled else "Đã tắt Cờ PK (Hòa bình)",
		f["color"])


func _spawn_enemy_for_map(map_id: String, spawn_idx: int = -1) -> void:
	if map_id != current_map_id:
		return
	var cfg: Dictionary = MAP_CONFIG[map_id]
	var kinds: Array = cfg["enemy_kinds"]
	var pts: Array = cfg["spawn_points"]
	var idx: int = spawn_idx if spawn_idx >= 0 else (randi() % pts.size())
	var pos: Vector2 = pts[idx % pts.size()]
	var kind: String = str(kinds[idx % kinds.size()])
	if map_id == "map_2" and pos.y < 340.0:
		kind = "flying_eye"

	var enemy := ENEMY_SCENE.instantiate()
	enemy.enemy_kind = kind
	enemy.max_hp = int(cfg["enemy_hp"])
	enemy.contact_damage = int(cfg["enemy_atk"])
	enemy.exp_reward = int(cfg["enemy_exp"])
	enemy.gold_reward = int(cfg["enemy_gold"])
	enemy.move_speed = float(cfg["enemy_speed"])
	enemy.modulate = cfg["enemy_tint"]
	enemy.global_position = pos
	enemy.target = player
	enemy.defeated.connect(_on_enemy_defeated)
	enemy.spawn_floating_text.connect(_spawn_floating_text)
	enemies_root.add_child(enemy)


func _spawn_other_player_for_map(map_id: String) -> void:
	var bot := OTHER_PLAYER_SCENE.instantiate()
	var idx: int = maxi(0, MAP_ORDER.find(map_id)) + (current_zone - 1)
	var chars := ["thief", "anomaly", "paladin", "knight"]
	var names := ["CaDic_99", "Pocolo_VN", "ThanhKySi", "Songoku_Z", "Broly_VIP", "Vegeta_Pro", "Gohan_99", "Fide_King", "Cell_Max", "Buu_Super", "Hit_S", "Jiren_Top"]
	var clans := ["Trái Đất Pro", "Namek VIP", "Xayda Legend", "Hoàng Gia", "Bóng Đêm", "Chiến Thần"]
	bot.bot_name = "%s_K%d" % [names[idx % names.size()], current_zone]
	bot.char_id = chars[idx % chars.size()]
	bot.bot_level = 10 + idx * 6
	bot.bot_power = 15000 + idx * 22000
	bot.bot_clan = clans[idx % clans.size()]
	bot.max_hp = 180 + idx * 120
	bot.atk = 16 + idx * 10
	bot.global_position = Vector2(520.0 if idx % 2 == 0 else 380.0, 580.0)
	bot.target = player
	bot.trade_requested.connect(_open_player_interact_panel)
	bot.spawn_floating_text.connect(_spawn_floating_text)
	other_players_root.add_child(bot)


func _open_player_interact_panel(other: Node2D) -> void:
	selected_other_player = other
	player_interact_panel.visible = true
	interact_info_label.text = "Tên: %s\nCấp: %d | Sức mạnh: %d\nHP: %d / %d\nBang hội: %s" % [
		other.bot_name, other.bot_level, other.bot_power, other.hp, other.max_hp, other.bot_clan
	]


func _open_trade_panel(other: Node2D) -> void:
	trade_panel.visible = true
	trade_info.text = "Đang giao dịch với [%s]\nChọn vật phẩm hoặc Vàng bên dưới để trao đổi:" % other.bot_name


func _on_enemy_defeated(exp_reward: int, gold_reward: int, drop_pos: Vector2) -> void:
	player.gain_exp(exp_reward)
	player.gain_power(exp_reward * 2, exp_reward * 3)
	player.add_gold(gold_reward)

	var roll := randf()
	if roll < 0.35:
		_spawn_drop("hp_potion", drop_pos)
	elif roll < 0.58:
		_spawn_drop("mp_potion", drop_pos)
	elif roll < 0.78:
		_spawn_drop("energy_core", drop_pos)
	elif roll < 0.94:
		_spawn_drop("upgrade_stone", drop_pos)

	if quest_active and current_quest_index < GAME_DATA.QUESTS.size():
		var q: Dictionary = GAME_DATA.QUESTS[current_quest_index]
		if quest_progress < q["target_count"]:
			quest_progress += 1
		_update_quest_ui()

	var map_snapshot := current_map_id
	var timer := get_tree().create_timer(2.8)
	timer.timeout.connect(func(): _spawn_enemy_for_map(map_snapshot))


func _spawn_drop(item_id: String, pos: Vector2) -> void:
	var drop := DROP_SCENE.instantiate()
	drop.item_id = item_id
	drop.global_position = Vector2(pos.x, clampf(pos.y, 140.0, 600.0))
	drops_root.call_deferred("add_child", drop)


func _open_npc_dialog(npc: Area2D = null) -> void:
	var role: String = "elder"
	if npc != null and is_instance_valid(npc):
		role = str(npc.get("npc_role"))

	if role == "merchant":
		_refresh_shop_panel()
		shop_panel.visible = true
		return
	elif role == "blacksmith":
		_refresh_blacksmith_panel()
		blacksmith_panel.visible = true
		return
	elif role == "guild":
		_refresh_clan_panel()
		clan_panel.visible = true
		return

	npc_dialog_panel.visible = true
	if current_quest_index >= GAME_DATA.QUESTS.size():
		npc_dialog_text.text = "Cháu làm rất tốt! Hiện tại cả Làng Khởi Đầu lẫn Hang Bóng Tối đều đã được dọn sạch."
		npc_action_btn.visible = false
		return

	var q: Dictionary = GAME_DATA.QUESTS[current_quest_index]
	var reward_name: String = GAME_DATA.ITEMS[q["reward_item"]]["name"]

	if not quest_active:
		npc_dialog_text.text = "%s\n\n%s\nPhần thưởng: %d EXP, %d Vàng, %s" % [
			q["title"], q["desc"], q["reward_exp"], q["reward_gold"], reward_name
		]
		npc_action_btn.text = "Nhận nhiệm vụ"
		npc_action_btn.visible = true
	elif quest_progress >= q["target_count"]:
		npc_dialog_text.text = "Xuất sắc! Cháu đã hoàn thành [%s]. Nhận phần thưởng ngay nhé!" % q["title"]
		npc_action_btn.text = "Nhận thưởng"
		npc_action_btn.visible = true
	else:
		npc_dialog_text.text = "Cháu đã hạ được %d / %d quái rồi. Cố lên nhé!" % [quest_progress, q["target_count"]]
		npc_action_btn.visible = false


func _on_npc_action_pressed() -> void:
	if current_quest_index >= GAME_DATA.QUESTS.size():
		return
	var q: Dictionary = GAME_DATA.QUESTS[current_quest_index]

	if not quest_active:
		quest_active = true
		quest_progress = 0
		npc_dialog_panel.visible = false
	elif quest_progress >= q["target_count"]:
		player.gain_exp(q["reward_exp"])
		player.add_gold(q["reward_gold"])
		player.add_item(q["reward_item"], 1)
		_spawn_floating_text(player.global_position + Vector2(0, -45), "HOÀN THÀNH NHIỆM VỤ!", Color(1.0, 0.9, 0.25))
		quest_active = false
		quest_progress = 0
		current_quest_index += 1
		npc_dialog_panel.visible = false

	_update_quest_ui()


func _update_quest_ui() -> void:
	if current_quest_index >= GAME_DATA.QUESTS.size():
		quest_desc_label.text = "Đã hoàn thành tất cả nhiệm vụ hiện có!"
		if current_npc != null:
			current_npc.set_quest_state("")
		return

	var q: Dictionary = GAME_DATA.QUESTS[current_quest_index]
	if not quest_active:
		quest_desc_label.text = "Gặp Trưởng Lão ở Làng Khởi Đầu (nhấn E) để nhận:\n• %s" % q["title"]
		if current_npc != null:
			current_npc.set_quest_state("!")
	elif quest_progress >= q["target_count"]:
		quest_desc_label.text = "Hoàn thành! Quay lại gặp Trưởng Lão (nhấn E) để nhận thưởng."
		if current_npc != null:
			current_npc.set_quest_state("?")
	else:
		quest_desc_label.text = "%s\nTiến độ: %d / %d" % [q["desc"], quest_progress, q["target_count"]]
		if current_npc != null:
			current_npc.set_quest_state("")


func _style_nro_inventory() -> void:
	var panel_sb := StyleBoxFlat.new()
	panel_sb.bg_color = Color(0.84, 0.72, 0.54, 0.98)
	panel_sb.border_color = Color(0.55, 0.28, 0.12, 1.0)
	panel_sb.set_border_width_all(3)
	panel_sb.set_corner_radius_all(8)
	inventory_panel.add_theme_stylebox_override("panel", panel_sb)

	var detail_sb := StyleBoxFlat.new()
	detail_sb.bg_color = Color(0.28, 0.17, 0.09, 0.96)
	detail_sb.border_color = Color(0.68, 0.44, 0.2, 1.0)
	detail_sb.set_border_width_all(2)
	detail_sb.set_corner_radius_all(6)
	$HUD/InventoryPanel/Margin/VBox/DetailBox.add_theme_stylebox_override("panel", detail_sb)

	var preview_sb := StyleBoxFlat.new()
	preview_sb.bg_color = Color(0.18, 0.28, 0.42, 0.92)
	preview_sb.border_color = Color(0.62, 0.4, 0.18, 1.0)
	preview_sb.set_border_width_all(2)
	preview_sb.set_corner_radius_all(6)
	$HUD/InventoryPanel/Margin/VBox/EquipStage/CenterStage/PreviewBox.add_theme_stylebox_override("panel", preview_sb)

	var close_sb := StyleBoxFlat.new()
	close_sb.bg_color = Color(0.85, 0.22, 0.15, 1.0)
	close_sb.set_corner_radius_all(4)
	$HUD/InventoryPanel/Margin/VBox/Header/CloseBtn.add_theme_stylebox_override("normal", close_sb)

	var cscale: float = GAME_DATA.get_character_scale(GAME_DATA.selected_character_id)
	var avatar := AnimatedSprite2D.new()
	avatar.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	avatar.position = Vector2(26, 28)
	avatar.scale = Vector2.ONE * (2.2 * cscale)
	avatar.sprite_frames = GAME_DATA.build_character_frames(GAME_DATA.selected_character_id)
	avatar.play("idle")
	inv_avatar_anchor.add_child(avatar)

	var preview := AnimatedSprite2D.new()
	preview.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	preview.position = Vector2(88, 66)
	preview.scale = Vector2.ONE * (3.6 * cscale)
	preview.sprite_frames = GAME_DATA.build_character_frames(GAME_DATA.selected_character_id)
	preview.play("idle")
	inv_preview_anchor.add_child(preview)

	# Nâng cấp Hành Trang: nút Bán đồ, Sắp xếp và đếm ô túi
	var detail_hbox: HBoxContainer = $HUD/InventoryPanel/Margin/VBox/DetailBox/Margin/HBox
	inv_sell_btn = Button.new()
	inv_sell_btn.custom_minimum_size = Vector2(62, 38)
	inv_sell_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	inv_sell_btn.focus_mode = Control.FOCUS_NONE
	inv_sell_btn.disabled = true
	inv_sell_btn.text = "Bán"
	inv_sell_btn.pressed.connect(func():
		if selected_inv_index >= 0 and selected_inv_index < player.inventory.size():
			player.sell_inventory_index(selected_inv_index)
	)
	detail_hbox.add_child(inv_sell_btn)

	var footer: HBoxContainer = $HUD/InventoryPanel/Margin/VBox/FooterBar
	inv_cap_label = Label.new()
	inv_cap_label.add_theme_font_size_override("font_size", 12)
	inv_cap_label.add_theme_color_override("font_color", Color(0.95, 0.92, 0.85))
	inv_cap_label.text = "Túi: 0/%d" % INVENTORY_CAPACITY
	footer.add_child(inv_cap_label)

	var sort_btn := Button.new()
	sort_btn.text = "Sắp xếp"
	sort_btn.focus_mode = Control.FOCUS_NONE
	sort_btn.pressed.connect(func():
		player.sort_inventory()
		selected_inv_index = -1
	)
	footer.add_child(sort_btn)


func _get_item_short_tag(item_id: String) -> String:
	match item_id:
		"hp_potion": return "HP"
		"mp_potion": return "KI"
		"senzu_bean": return "Đậu"
		"wood_sword": return "Kiếm"
		"iron_blade": return "Đao"
		"dragon_sword": return "Rồng"
		"leather_armor": return "Giáp"
		"gold_armor": return "Vàng"
		"power_ring": return "Nhẫn"
		"angel_wings": return "Cánh"
		"energy_core": return "Lõi"
		"upgrade_stone": return "Đá"
		_: return "Đồ"


func _refresh_inventory_ui() -> void:
	for child in inventory_grid.get_children():
		child.queue_free()

	if selected_inv_index >= player.inventory.size():
		selected_inv_index = player.inventory.size() - 1

	for i in INVENTORY_CAPACITY:
		var slot_btn := Button.new()
		slot_btn.custom_minimum_size = Vector2(72, 72)
		slot_btn.focus_mode = Control.FOCUS_NONE

		var slot_sb := StyleBoxFlat.new()
		var is_selected: bool = (i == selected_inv_index and i < player.inventory.size())
		slot_sb.bg_color = Color(0.32, 0.22, 0.13, 0.95) if i < player.inventory.size() else Color(0.15, 0.1, 0.06, 0.85)
		slot_sb.border_color = Color(1.0, 0.88, 0.25, 1.0) if is_selected else Color(0.55, 0.39, 0.18, 1.0)
		slot_sb.set_border_width_all(3 if is_selected else 2)
		slot_sb.set_corner_radius_all(6)
		slot_btn.add_theme_stylebox_override("normal", slot_sb)
		slot_btn.add_theme_stylebox_override("hover", slot_sb)
		slot_btn.add_theme_stylebox_override("pressed", slot_sb)

		if i < player.inventory.size():
			var slot: Dictionary = player.inventory[i]
			var data: Dictionary = GAME_DATA.ITEMS[slot["id"]]

			if data.has("icon") and ResourceLoader.exists(str(data["icon"])):
				var tex := TextureRect.new()
				tex.texture = load(str(data["icon"]))
				tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				tex.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				tex.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				tex.set_anchors_preset(Control.PRESET_FULL_RECT)
				tex.offset_left = 8
				tex.offset_top = 8
				tex.offset_right = -8
				tex.offset_bottom = -8
				tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
				slot_btn.add_child(tex)
			else:
				var icon_box := ColorRect.new()
				icon_box.color = data.get("color", Color(0.6, 0.6, 0.6))
				icon_box.set_anchors_preset(Control.PRESET_CENTER)
				icon_box.offset_left = -20
				icon_box.offset_top = -22
				icon_box.offset_right = 20
				icon_box.offset_bottom = 14
				icon_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
				slot_btn.add_child(icon_box)

				var tag := Label.new()
				tag.text = _get_item_short_tag(slot["id"])
				tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				tag.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				tag.add_theme_font_size_override("font_size", 12)
				tag.add_theme_color_override("font_color", Color.WHITE)
				tag.set_anchors_preset(Control.PRESET_FULL_RECT)
				tag.mouse_filter = Control.MOUSE_FILTER_IGNORE
				icon_box.add_child(tag)

			var qty_lbl := Label.new()
			qty_lbl.text = "x%d" % int(slot["qty"])
			qty_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			qty_lbl.vertical_alignment = VERTICAL_ALIGNMENT_BOTTOM
			qty_lbl.add_theme_font_size_override("font_size", 12)
			qty_lbl.add_theme_color_override("font_color", Color(1.0, 0.95, 0.65))
			qty_lbl.set_anchors_preset(Control.PRESET_FULL_RECT)
			qty_lbl.offset_right = -5
			qty_lbl.offset_bottom = -3
			qty_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
			slot_btn.add_child(qty_lbl)

			var idx: int = i
			slot_btn.pressed.connect(func():
				if selected_inv_index == idx:
					player.use_inventory_index(idx)
				else:
					selected_inv_index = idx
					_refresh_inventory_ui()
			)
		else:
			slot_btn.disabled = true

		inventory_grid.add_child(slot_btn)

	_update_inventory_detail()


func _style_equip_slot(btn: Button, item_id: String, empty_label: String) -> void:
	var has_item: bool = (item_id != "")
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.35, 0.24, 0.14, 0.96) if has_item else Color(0.16, 0.1, 0.06, 0.85)
	sb.border_color = Color(1.0, 0.84, 0.28, 1.0) if has_item else Color(0.55, 0.39, 0.18, 1.0)
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(6)
	btn.add_theme_stylebox_override("normal", sb)
	btn.add_theme_stylebox_override("hover", sb)
	btn.add_theme_stylebox_override("pressed", sb)
	if has_item:
		var slot_key: String = "weapon" if empty_label == "Vũ khí" else ("armor" if empty_label == "Áo" else ("ring" if empty_label == "Nhẫn" else "skin"))
		var lvl: int = int(player.equip_levels.get(slot_key, 0))
		btn.text = "%s\n(+%d)" % [_get_item_short_tag(item_id), lvl] if lvl > 0 else "%s\n(Mặc)" % _get_item_short_tag(item_id)
		btn.add_theme_color_override("font_color", Color(1.0, 0.94, 0.6))
		btn.disabled = false
	else:
		btn.text = empty_label
		btn.add_theme_color_override("font_color", Color(0.75, 0.72, 0.68))
		btn.disabled = true


func _update_inventory_detail() -> void:
	var max_hp: int = player.get_max_hp()
	var max_mp: int = player.get_max_mp()
	var crit: int = player.get_total_crit()
	inv_header_stats.text = "HP: %d / %d  |  KI: %d / %d\nSức đánh: %d  |  Giáp: %d, Chí mạng: %d%%" % [
		player.hp, max_hp, int(player.mp), max_mp, player.get_total_atk(), player.get_total_def(), crit
	]
	var hp_bonus: int = ((GAME_DATA.ITEMS[player.equipped["armor"]].get("hp_bonus", 0) + int(player.equip_levels["armor"]) * 15) if player.equipped["armor"] != "" else 0) + (GAME_DATA.ITEMS[player.equipped["skin"]].get("hp_bonus", 0) if player.equipped.get("skin", "") != "" else 0)
	var atk_bonus: int = ((GAME_DATA.ITEMS[player.equipped["weapon"]].get("atk_bonus", 0) + int(player.equip_levels["weapon"]) * 4) if player.equipped["weapon"] != "" else 0) + (GAME_DATA.ITEMS[player.equipped["ring"]].get("atk_bonus", 0) if player.equipped.get("ring", "") != "" else 0)
	var def_bonus: int = ((GAME_DATA.ITEMS[player.equipped["armor"]].get("def_bonus", 0) + int(player.equip_levels["armor"]) * 2) if player.equipped["armor"] != "" else 0) + (GAME_DATA.ITEMS[player.equipped["skin"]].get("def_bonus", 0) if player.equipped.get("skin", "") != "" else 0)
	inv_bonus_label.text = "HP+%d, ATK+%d, DEF+%d | Bang+%d%%\nChí mạng: %d%% | SM: %d" % [hp_bonus, atk_bonus, def_bonus, player.get_clan_buff_pct(), crit, player.power]

	inv_gold_label.text = "🟡 Vàng: %d" % player.gold
	if inv_cap_label != null:
		inv_cap_label.text = "Túi: %d/%d" % [player.inventory.size(), INVENTORY_CAPACITY]
	_style_equip_slot(btn_equip_weapon, player.equipped["weapon"], "Vũ khí")
	_style_equip_slot(btn_equip_armor, player.equipped["armor"], "Áo")
	_style_equip_slot(btn_equip_ring, player.equipped.get("ring", ""), "Nhẫn")
	_style_equip_slot(btn_equip_skin, player.equipped.get("skin", ""), "Cải trang")

	if selected_inv_index < 0 or selected_inv_index >= player.inventory.size():
		inv_detail_name.text = "Chọn một ô vật phẩm"
		inv_detail_desc.text = "Bấm 1 lần để xem thông tin, bấm lần nữa hoặc nút Dùng/Mặc để sử dụng."
		inv_use_btn.disabled = true
		inv_use_btn.text = "Dùng / Mặc"
		if inv_sell_btn != null:
			inv_sell_btn.disabled = true
			inv_sell_btn.text = "Bán"
		return

	var slot: Dictionary = player.inventory[selected_inv_index]
	var data: Dictionary = GAME_DATA.ITEMS[slot["id"]]
	inv_detail_name.text = "%s (x%d)" % [data["name"], int(slot["qty"])]
	inv_detail_desc.text = data["desc"]

	var sell_val: int = int(data.get("sell", 10))
	if inv_sell_btn != null:
		inv_sell_btn.disabled = false
		inv_sell_btn.text = "Bán +%dV" % sell_val

	var item_type: String = data["type"]
	if item_type == "consumable":
		inv_use_btn.disabled = false
		inv_use_btn.text = "Sử dụng"
	elif item_type == "weapon" or item_type == "armor" or item_type == "ring" or item_type == "skin":
		inv_use_btn.disabled = false
		inv_use_btn.text = "Trang bị"
	else:
		inv_use_btn.disabled = true
		inv_use_btn.text = "Nguyên liệu"


func _update_hud() -> void:
	var max_hp: int = player.get_max_hp()
	var max_mp: int = player.get_max_mp()
	info_label.text = "%s  |  Lv.%d  |  Vàng: %d" % [GAME_DATA.player_name, player.level, player.gold]

	hp_bar.max_value = max_hp
	hp_bar.value = player.hp
	hp_label.text = "HP: %d / %d" % [player.hp, max_hp]

	mp_bar.max_value = max_mp
	mp_bar.value = player.mp
	mp_label.text = "KI: %d / %d" % [int(player.mp), max_mp]

	exp_bar.max_value = player.exp_to_next
	exp_bar.value = player.exp
	exp_label.text = "Sức mạnh: %d | Tiềm năng: %d" % [player.power, player.potential]

	char_stats_label.text = "Cấp: %d | SM: %d | Tiềm năng: %d | Bang: +%d%%\nHP: %d | KI: %d | ATK: %d | DEF: %d | Chí mạng: %d%%" % [
		player.level, player.power, player.potential, player.get_clan_buff_pct(), max_hp, max_mp, player.get_total_atk(), player.get_total_def(), player.get_total_crit()
	]
	_refresh_stat_upgrades()

	var w_lvl: int = int(player.equip_levels["weapon"])
	var a_lvl: int = int(player.equip_levels["armor"])
	var w_name: String = (GAME_DATA.ITEMS[player.equipped["weapon"]]["name"] + (" (+%d)" % w_lvl if w_lvl > 0 else "")) if player.equipped["weapon"] != "" else "(Chưa mặc)"
	var a_name: String = (GAME_DATA.ITEMS[player.equipped["armor"]]["name"] + (" (+%d)" % a_lvl if a_lvl > 0 else "")) if player.equipped["armor"] != "" else "(Chưa mặc)"
	char_equip_label.text = "Trang bị (Đá Nâng Cấp: %d):\n• Vũ khí: %s\n• Áo giáp: %s" % [player.get_item_count("upgrade_stone"), w_name, a_name]
	btn_up_weapon.disabled = (player.equipped["weapon"] == "")
	btn_up_armor.disabled = (player.equipped["armor"] == "")
	_update_inventory_detail()
	if clan_panel != null and clan_panel.visible:
		_refresh_clan_panel()
	if blacksmith_panel != null and blacksmith_panel.visible:
		_refresh_blacksmith_panel()


func _refresh_stat_upgrades() -> void:
	for child in stat_upgrade_box.get_children():
		child.queue_free()

	var rows := [
		{"key": "hp", "label": "+20 HP gốc"},
		{"key": "mp", "label": "+15 KI gốc"},
		{"key": "atk", "label": "+3 Sức đánh"},
		{"key": "def", "label": "+1 Giáp"},
		{"key": "crit", "label": "+1% Chí mạng"},
	]
	for r in rows:
		var cost: int = player.get_upgrade_cost(r["key"])
		var btn := Button.new()
		btn.focus_mode = Control.FOCUS_NONE
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.text = "%s  (Tốn %d Tiềm năng)" % [r["label"], cost]
		btn.disabled = (player.potential < cost) or (r["key"] == "crit" and player.crit_chance >= 60)
		var k: String = r["key"]
		btn.pressed.connect(func(): player.upgrade_stat(k))
		stat_upgrade_box.add_child(btn)


func _on_player_died() -> void:
	game_over_panel.visible = true


func _spawn_floating_text(pos: Vector2, text: String, color: Color) -> void:
	var ft := FLOATING_TEXT_SCENE.instantiate()
	ft.global_position = pos + Vector2(randf_range(-10.0, 10.0), 0.0)
	add_child(ft)
	ft.setup(text, color)


func _create_popup_panel(title_text: String, rect_pos: Vector2, rect_size: Vector2) -> Dictionary:
	var panel := PanelContainer.new()
	panel.visible = false
	panel.offset_left = rect_pos.x
	panel.offset_top = rect_pos.y
	panel.offset_right = rect_pos.x + rect_size.x
	panel.offset_bottom = rect_pos.y + rect_size.y
	$HUD.add_child(panel)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 14)
	margin.add_theme_constant_override("margin_top", 12)
	margin.add_theme_constant_override("margin_right", 14)
	margin.add_theme_constant_override("margin_bottom", 12)
	panel.add_child(margin)

	var vbox := VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 8)
	margin.add_child(vbox)

	var header := HBoxContainer.new()
	vbox.add_child(header)

	var title := Label.new()
	title.text = title_text
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title.add_theme_font_size_override("font_size", 18)
	title.add_theme_color_override("font_color", Color(1.0, 0.88, 0.35))
	header.add_child(title)

	var close_btn := Button.new()
	close_btn.text = "X"
	close_btn.focus_mode = Control.FOCUS_NONE
	close_btn.pressed.connect(func(): panel.visible = false)
	header.add_child(close_btn)

	return {"panel": panel, "vbox": vbox}


func _build_extra_panels() -> void:
	# Thêm nút Bang hội vào Menu Chức năng bên trái
	btn_mob_interact = Button.new()
	btn_mob_interact.visible = false
	btn_mob_interact.focus_mode = Control.FOCUS_NONE
	btn_mob_interact.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	btn_mob_interact.offset_left = -220.0
	btn_mob_interact.offset_top = -236.0
	btn_mob_interact.offset_right = -24.0
	btn_mob_interact.offset_bottom = -182.0
	btn_mob_interact.add_theme_font_size_override("font_size", 15)
	btn_mob_interact.pressed.connect(_on_mobile_interact_pressed)
	mobile_controls.add_child(btn_mob_interact)

	var drawer_vbox: VBoxContainer = $HUD/LeftDrawerPanel/Margin/VBox
	var btn_drawer_zone := Button.new()
	btn_drawer_zone.text = "Đổi Khu (Khu 1-5)"
	btn_drawer_zone.focus_mode = Control.FOCUS_NONE
	btn_drawer_zone.pressed.connect(func():
		_refresh_zone_panel()
		zone_panel.visible = not zone_panel.visible
		_close_left_drawer()
	)
	drawer_vbox.add_child(btn_drawer_zone)

	var btn_drawer_clan := Button.new()
	btn_drawer_clan.text = "Bang hội"
	btn_drawer_clan.focus_mode = Control.FOCUS_NONE
	btn_drawer_clan.pressed.connect(func():
		_refresh_clan_panel()
		clan_panel.visible = not clan_panel.visible
		_close_left_drawer()
	)
	drawer_vbox.add_child(btn_drawer_clan)

	# 1. Bảng Bang Hội
	var clan_ui := _create_popup_panel("BANG HỘI CHIẾN BINH", Vector2(410, 120), Vector2(460, 440))
	clan_panel = clan_ui["panel"]
	var cvbox: VBoxContainer = clan_ui["vbox"]

	clan_info_label = Label.new()
	clan_info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	cvbox.add_child(clan_info_label)

	var rename_row := HBoxContainer.new()
	rename_row.add_theme_constant_override("separation", 6)
	cvbox.add_child(rename_row)

	clan_name_input = LineEdit.new()
	clan_name_input.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	clan_name_input.placeholder_text = "Tên bang mới..."
	clan_name_input.max_length = 18
	rename_row.add_child(clan_name_input)

	var btn_rename := Button.new()
	btn_rename.text = "Đổi tên (100V)"
	btn_rename.focus_mode = Control.FOCUS_NONE
	btn_rename.pressed.connect(func():
		var new_name := clan_name_input.text.strip_edges()
		if new_name == "":
			return
		if player.gold < 100:
			_spawn_floating_text(player.global_position + Vector2(0, -48), "Cần 100 Vàng để đổi tên Bang!", Color(1.0, 0.45, 0.4))
			return
		player.gold -= 100
		player.clan_name = new_name
		clan_name_input.text = ""
		player.stats_changed.emit()
		_refresh_clan_panel()
		_spawn_floating_text(player.global_position + Vector2(0, -48), "Đã đổi tên Bang thành [%s]!" % new_name, Color(1.0, 0.9, 0.35))
	)
	rename_row.add_child(btn_rename)

	var action_row := HBoxContainer.new()
	action_row.add_theme_constant_override("separation", 8)
	cvbox.add_child(action_row)

	var btn_donate := Button.new()
	btn_donate.text = "Đóng góp 50V (+50 ĐB)"
	btn_donate.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	btn_donate.focus_mode = Control.FOCUS_NONE
	btn_donate.pressed.connect(func():
		if player.gold < 50:
			_spawn_floating_text(player.global_position + Vector2(0, -48), "Không đủ 50 Vàng!", Color(1.0, 0.45, 0.4))
			return
		player.gold -= 50
		player.clan_points += 50
		while player.clan_points >= player.clan_level * 100:
			player.clan_points -= player.clan_level * 100
			player.clan_level += 1
			_spawn_floating_text(player.global_position + Vector2(0, -56), "BANG HỘI LÊN CẤP %d!" % player.clan_level, Color(1.0, 0.88, 0.25))
		player.hp = mini(player.hp, player.get_max_hp())
		player.stats_changed.emit()
		_refresh_clan_panel()
	)
	action_row.add_child(btn_donate)

	clan_gift_btn = Button.new()
	clan_gift_btn.text = "Nhận Quà Bang"
	clan_gift_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	clan_gift_btn.focus_mode = Control.FOCUS_NONE
	clan_gift_btn.pressed.connect(func():
		var now_sec := int(Time.get_ticks_msec() / 1000)
		if now_sec < clan_gift_cooldown_until:
			_spawn_floating_text(player.global_position + Vector2(0, -48), "Chờ %ds nữa!" % (clan_gift_cooldown_until - now_sec), Color(1.0, 0.65, 0.4))
			return
		clan_gift_cooldown_until = now_sec + 60
		player.add_item("senzu_bean", 1)
		player.potential += 50 * player.clan_level
		player.stats_changed.emit()
		_spawn_floating_text(player.global_position + Vector2(0, -48), "Quà Bang: +1 Đậu Thần, +%d Tiềm năng!" % (50 * player.clan_level), Color(0.45, 1.0, 0.65))
		_refresh_clan_panel()
	)
	action_row.add_child(clan_gift_btn)

	var mem_scroll := ScrollContainer.new()
	mem_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	cvbox.add_child(mem_scroll)

	clan_members_label = Label.new()
	clan_members_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	mem_scroll.add_child(clan_members_label)

	# 2. Cửa Hàng Thương Nhân
	var shop_ui := _create_popup_panel("CỬA HÀNG THƯƠNG NHÂN", Vector2(400, 120), Vector2(480, 450))
	shop_panel = shop_ui["panel"]
	var svbox: VBoxContainer = shop_ui["vbox"]

	var shop_scroll := ScrollContainer.new()
	shop_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	svbox.add_child(shop_scroll)

	shop_list_vbox = VBoxContainer.new()
	shop_list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shop_list_vbox.add_theme_constant_override("separation", 6)
	shop_scroll.add_child(shop_list_vbox)

	# 3. Lò Rèn Thợ Rèn
	var bs_ui := _create_popup_panel("LÒ RÈN THỢ RÈN", Vector2(430, 150), Vector2(420, 360))
	blacksmith_panel = bs_ui["panel"]
	var bvbox: VBoxContainer = bs_ui["vbox"]

	blacksmith_info_label = Label.new()
	blacksmith_info_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	bvbox.add_child(blacksmith_info_label)

	var bs_up_w := Button.new()
	bs_up_w.text = "Cường hóa Vũ khí đang mặc"
	bs_up_w.focus_mode = Control.FOCUS_NONE
	bs_up_w.pressed.connect(func():
		var res: Dictionary = player.upgrade_equipment("weapon")
		_spawn_floating_text(player.global_position + Vector2(0, -56), res["msg"], Color(1.0, 0.9, 0.4) if res["ok"] else Color(1.0, 0.5, 0.4))
		_refresh_blacksmith_panel()
	)
	bvbox.add_child(bs_up_w)

	var bs_up_a := Button.new()
	bs_up_a.text = "Cường hóa Áo giáp đang mặc"
	bs_up_a.focus_mode = Control.FOCUS_NONE
	bs_up_a.pressed.connect(func():
		var res: Dictionary = player.upgrade_equipment("armor")
		_spawn_floating_text(player.global_position + Vector2(0, -56), res["msg"], Color(1.0, 0.9, 0.4) if res["ok"] else Color(1.0, 0.5, 0.4))
		_refresh_blacksmith_panel()
	)
	bvbox.add_child(bs_up_a)

	var bs_craft := Button.new()
	bs_craft.text = "Đổi 2 Lõi Năng Lượng -> 1 Đá Nâng Cấp"
	bs_craft.focus_mode = Control.FOCUS_NONE
	bs_craft.pressed.connect(func():
		if player.consume_item_by_id("energy_core", 2):
			player.add_item("upgrade_stone", 1)
			_spawn_floating_text(player.global_position + Vector2(0, -48), "Chế tạo: +1 Đá Nâng Cấp!", Color(0.88, 0.55, 1.0))
			_refresh_blacksmith_panel()
		else:
			_spawn_floating_text(player.global_position + Vector2(0, -48), "Cần 2 Lõi Năng Lượng!", Color(1.0, 0.45, 0.4))
	)
	bvbox.add_child(bs_craft)

	var bs_sell_core := Button.new()
	bs_sell_core.text = "Đổi 1 Lõi Năng Lượng -> 40 Vàng"
	bs_sell_core.focus_mode = Control.FOCUS_NONE
	bs_sell_core.pressed.connect(func():
		if player.consume_item_by_id("energy_core", 1):
			player.add_gold(40)
			_spawn_floating_text(player.global_position + Vector2(0, -48), "+40 Vàng!", Color(1.0, 0.9, 0.35))
			_refresh_blacksmith_panel()
		else:
			_spawn_floating_text(player.global_position + Vector2(0, -48), "Không có Lõi Năng Lượng!", Color(1.0, 0.45, 0.4))
	)
	bvbox.add_child(bs_sell_core)


func _invite_to_clan(other: Node2D) -> void:
	for m in player.clan_members:
		if m["name"] == other.bot_name:
			_spawn_floating_text(player.global_position + Vector2(0, -48), "%s đã ở trong Bang [%s]!" % [other.bot_name, player.clan_name], Color(1.0, 0.85, 0.4))
			return
	player.clan_members.append({
		"name": other.bot_name,
		"role": "Thành viên",
		"level": other.bot_level,
		"power": other.bot_power,
	})
	other.bot_clan = player.clan_name
	player.clan_points += 25
	if player.clan_points >= player.clan_level * 100:
		player.clan_points -= player.clan_level * 100
		player.clan_level += 1
	_spawn_floating_text(player.global_position + Vector2(0, -48), "%s đã gia nhập Bang [%s]! (+25 ĐB)" % [other.bot_name, player.clan_name], Color(1.0, 0.88, 0.35))


func _refresh_clan_panel() -> void:
	if clan_info_label == null:
		return
	if player.clan_members.size() > 0:
		player.clan_members[0]["level"] = player.level
		player.clan_members[0]["power"] = player.power

	var total_power: int = 0
	var lines: Array[String] = ["Danh sách thành viên (%d):" % player.clan_members.size()]
	for i in player.clan_members.size():
		var m: Dictionary = player.clan_members[i]
		total_power += int(m["power"])
		lines.append("%d. %s [%s] — Lv.%d | SM: %d" % [i + 1, m["name"], m["role"], int(m["level"]), int(m["power"])])

	var next_pts: int = player.clan_level * 100
	clan_info_label.text = "Bang: [%s]  |  Cấp %d  (%d/%d ĐB)\nBuff toàn bang: +%d%% HP & Sức đánh\nTổng sức mạnh Bang: %d  |  Vàng của bạn: %d" % [
		player.clan_name, player.clan_level, player.clan_points, next_pts, player.get_clan_buff_pct(), total_power, player.gold
	]
	clan_members_label.text = "\n".join(lines)


func _refresh_shop_panel() -> void:
	if shop_list_vbox == null:
		return
	for child in shop_list_vbox.get_children():
		child.queue_free()

	for item_id in SHOP_ITEMS:
		var data: Dictionary = GAME_DATA.ITEMS[item_id]
		var price: int = int(data.get("price", 50))
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)

		var lbl := Label.new()
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		lbl.add_theme_font_size_override("font_size", 12)
		lbl.text = "%s — %s" % [data["name"], data["desc"]]
		row.add_child(lbl)

		var buy_btn := Button.new()
		buy_btn.custom_minimum_size = Vector2(96, 34)
		buy_btn.focus_mode = Control.FOCUS_NONE
		buy_btn.text = "Mua %dV" % price
		var iid: String = item_id
		var p: int = price
		buy_btn.pressed.connect(func():
			if player.gold < p:
				_spawn_floating_text(player.global_position + Vector2(0, -48), "Không đủ %d Vàng!" % p, Color(1.0, 0.45, 0.4))
				return
			player.gold -= p
			player.add_item(iid, 1)
			player.stats_changed.emit()
			_spawn_floating_text(player.global_position + Vector2(0, -48), "Đã mua %s!" % GAME_DATA.ITEMS[iid]["name"], Color(0.55, 1.0, 0.75))
		)
		row.add_child(buy_btn)
		shop_list_vbox.add_child(row)


func _refresh_blacksmith_panel() -> void:
	if blacksmith_info_label == null:
		return
	var stones: int = player.get_item_count("upgrade_stone")
	var cores: int = player.get_item_count("energy_core")
	blacksmith_info_label.text = "Vàng: %d  |  Đá Nâng Cấp: %d  |  Lõi Năng Lượng: %d\nCường hóa giúp tăng +4 ATK (Vũ khí) hoặc +15 HP, +2 Giáp (Áo)." % [
		player.gold, stones, cores
	]


	# 4. Bảng Đổi Khu (1..5)
	if zone_panel == null:
		var zone_ui := _create_popup_panel("CHỌN KHU VỰC (CHANNEL)", Vector2(460, 170), Vector2(360, 320))
		zone_panel = zone_ui["panel"]
		zone_list_vbox = VBoxContainer.new()
		zone_list_vbox.add_theme_constant_override("separation", 6)
		zone_ui["vbox"].add_child(zone_list_vbox)

	# 5. Rương Đồ Ở Nhà (15 ô)
	if chest_panel == null:
		var chest_ui := _create_popup_panel("RƯƠNG ĐỒ Ở NHÀ", Vector2(340, 110), Vector2(600, 480))
		chest_panel = chest_ui["panel"]
		var ch_vbox: VBoxContainer = chest_ui["vbox"]

		chest_info_label = Label.new()
		chest_info_label.text = "Bấm vào vật phẩm để Cất vào Rương hoặc Lấy ra Hành trang."
		ch_vbox.add_child(chest_info_label)

		var cols := HBoxContainer.new()
		cols.size_flags_vertical = Control.SIZE_EXPAND_FILL
		cols.add_theme_constant_override("separation", 12)
		ch_vbox.add_child(cols)

		var left_box := VBoxContainer.new()
		left_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cols.add_child(left_box)
		var l_lbl := Label.new()
		l_lbl.text = "📦 Trong Rương (Ấn để Lấy ra)"
		l_lbl.add_theme_color_override("font_color", Color(1.0, 0.88, 0.35))
		left_box.add_child(l_lbl)
		var l_scroll := ScrollContainer.new()
		l_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
		left_box.add_child(l_scroll)
		chest_grid_vbox = VBoxContainer.new()
		chest_grid_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		chest_grid_vbox.add_theme_constant_override("separation", 4)
		l_scroll.add_child(chest_grid_vbox)

		var right_box := VBoxContainer.new()
		right_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		cols.add_child(right_box)
		var r_lbl := Label.new()
		r_lbl.text = "🎒 Hành Trang (Ấn để Cất vào)"
		r_lbl.add_theme_color_override("font_color", Color(0.55, 0.95, 1.0))
		right_box.add_child(r_lbl)
		var r_scroll := ScrollContainer.new()
		r_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
		right_box.add_child(r_scroll)
		chest_bag_vbox = VBoxContainer.new()
		chest_bag_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		chest_bag_vbox.add_theme_constant_override("separation", 4)
		r_scroll.add_child(chest_bag_vbox)


func _refresh_zone_panel() -> void:
	if zone_panel == null:
		_refresh_blacksmith_panel()
	if zone_list_vbox == null:
		return
	for child in zone_list_vbox.get_children():
		child.queue_free()

	if current_map_id == "map_home":
		var lbl := Label.new()
		lbl.text = "Nhà Của Bạn là khu vực riêng tư, không cần đổi khu."
		lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		zone_list_vbox.add_child(lbl)
		return

	for z in range(1, MAX_ZONES + 1):
		var btn := Button.new()
		btn.custom_minimum_size = Vector2(0, 36)
		btn.focus_mode = Control.FOCUS_NONE
		if z == current_zone:
			btn.text = "Khu %d (Đang ở đây)" % z
			btn.disabled = true
		else:
			btn.text = "Chuyển sang Khu %d" % z
			var target_z: int = z
			btn.pressed.connect(func():
				zone_panel.visible = false
				_load_map(current_map_id, player.global_position.x, target_z)
				_spawn_floating_text(player.global_position + Vector2(0, -48), "Đã chuyển sang Khu %d!" % target_z, Color(0.55, 0.95, 1.0))
			)
		zone_list_vbox.add_child(btn)


func _refresh_chest_panel() -> void:
	if chest_panel == null:
		_refresh_blacksmith_panel()
	if chest_grid_vbox == null or chest_bag_vbox == null:
		return
	for child in chest_grid_vbox.get_children():
		child.queue_free()
	for child in chest_bag_vbox.get_children():
		child.queue_free()

	chest_info_label.text = "Rương Đồ: %d / %d ô  |  Hành Trang: %d / %d ô" % [
		player.chest_inventory.size(), player.CHEST_CAPACITY, player.inventory.size(), INVENTORY_CAPACITY
	]

	for i in player.chest_inventory.size():
		var slot: Dictionary = player.chest_inventory[i]
		var data: Dictionary = GAME_DATA.ITEMS.get(slot["id"], {})
		var btn := Button.new()
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.focus_mode = Control.FOCUS_NONE
		btn.text = "%s (x%d)  [Lấy ra]" % [data.get("name", slot["id"]), int(slot["qty"])]
		var idx: int = i
		btn.pressed.connect(func():
			player.withdraw_from_chest(idx)
			_refresh_chest_panel()
			_save_game()
		)
		chest_grid_vbox.add_child(btn)

	for i in player.inventory.size():
		var slot: Dictionary = player.inventory[i]
		var data: Dictionary = GAME_DATA.ITEMS.get(slot["id"], {})
		var btn := Button.new()
		btn.alignment = HORIZONTAL_ALIGNMENT_LEFT
		btn.focus_mode = Control.FOCUS_NONE
		btn.text = "%s (x%d)  [Cất vào]" % [data.get("name", slot["id"]), int(slot["qty"])]
		var idx: int = i
		btn.pressed.connect(func():
			player.deposit_to_chest(idx)
			_refresh_chest_panel()
			_save_game()
		)
		chest_bag_vbox.add_child(btn)


func _on_home_interact(role: String, _obj: Area2D) -> void:
	if role == "chest":
		_refresh_chest_panel()
		chest_panel.visible = true
	elif role == "campfire":
		if home_chicken_eaten:
			_spawn_floating_text(player.global_position + Vector2(0, -48), "Đã ăn Gà Quay rồi! Ra khỏi nhà rồi vào lại nhé.", Color(1.0, 0.7, 0.35))
		else:
			home_chicken_eaten = true
			player.hp = player.get_max_hp()
			player.mp = float(player.get_max_mp())
			player.stats_changed.emit()
			_spawn_floating_text(player.global_position + Vector2(0, -52), "🍗 Ăn Gà Quay: Hồi đầy 100% HP & KI!", Color(1.0, 0.85, 0.25))
	elif role == "herb":
		if herb_ready_count > 0:
			var count := herb_ready_count
			herb_ready_count = 0
			player.add_item("senzu_bean", count)
			_spawn_floating_text(player.global_position + Vector2(0, -48), "🌿 Thu hoạch +%d Linh Chi Thảo!" % count, Color(0.4, 1.0, 0.65))
			_save_game()
		else:
			var wait_sec := ceili(HERB_GROW_SEC - herb_timer)
			_spawn_floating_text(player.global_position + Vector2(0, -48), "Linh Chi đang mọc... Còn %ds!" % wait_sec, Color(0.75, 0.95, 0.8))


func _save_game() -> void:
	var data := {
		"map_id": current_map_id,
		"zone": current_zone,
		"pos_x": player.global_position.x,
		"char_id": GAME_DATA.selected_character_id,
		"player_name": GAME_DATA.player_name,
		"level": player.level,
		"exp": player.exp,
		"exp_to_next": player.exp_to_next,
		"gold": player.gold,
		"power": player.power,
		"potential": player.potential,
		"base_max_hp": player.base_max_hp,
		"base_max_mp": player.base_max_mp,
		"base_atk": player.base_atk,
		"base_def": player.base_def,
		"crit_chance": player.crit_chance,
		"stat_upgrades": player.stat_upgrades,
		"equip_levels": player.equip_levels,
		"equipped": player.equipped,
		"inventory": player.inventory,
		"chest_inventory": player.chest_inventory,
		"clan_name": player.clan_name,
		"clan_level": player.clan_level,
		"clan_points": player.clan_points,
		"clan_members": player.clan_members,
		"current_quest_index": current_quest_index,
		"quest_active": quest_active,
		"quest_progress": quest_progress,
		"herb_ready_count": herb_ready_count,
	}
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(data))
		f.close()


func _load_game() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		return false
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return false
	var d: Dictionary = parsed
	is_loading_save = true
	player.level = int(d.get("level", player.level))
	player.exp = int(d.get("exp", player.exp))
	player.exp_to_next = int(d.get("exp_to_next", player.exp_to_next))
	player.gold = int(d.get("gold", player.gold))
	player.power = int(d.get("power", player.power))
	player.potential = int(d.get("potential", player.potential))
	player.base_max_hp = int(d.get("base_max_hp", player.base_max_hp))
	player.base_max_mp = int(d.get("base_max_mp", player.base_max_mp))
	player.base_atk = int(d.get("base_atk", player.base_atk))
	player.base_def = int(d.get("base_def", player.base_def))
	player.crit_chance = int(d.get("crit_chance", player.crit_chance))
	if typeof(d.get("stat_upgrades")) == TYPE_DICTIONARY:
		player.stat_upgrades = d["stat_upgrades"]
	if typeof(d.get("equip_levels")) == TYPE_DICTIONARY:
		player.equip_levels = d["equip_levels"]
	if typeof(d.get("equipped")) == TYPE_DICTIONARY:
		for k in d["equipped"]:
			player.equipped[k] = str(d["equipped"][k])
	if typeof(d.get("inventory")) == TYPE_ARRAY:
		player.inventory.clear()
		for item in d["inventory"]:
			player.inventory.append({"id": str(item["id"]), "qty": int(item["qty"])})
	if typeof(d.get("chest_inventory")) == TYPE_ARRAY:
		player.chest_inventory.clear()
		for item in d["chest_inventory"]:
			player.chest_inventory.append({"id": str(item["id"]), "qty": int(item["qty"])})
	player.clan_name = str(d.get("clan_name", player.clan_name))
	player.clan_level = int(d.get("clan_level", player.clan_level))
	player.clan_points = int(d.get("clan_points", player.clan_points))
	if typeof(d.get("clan_members")) == TYPE_ARRAY and d["clan_members"].size() > 0:
		player.clan_members.clear()
		for m in d["clan_members"]:
			player.clan_members.append(m)
	current_quest_index = int(d.get("current_quest_index", 0))
	quest_active = bool(d.get("quest_active", false))
	quest_progress = int(d.get("quest_progress", 0))
	herb_ready_count = int(d.get("herb_ready_count", 2))
	player.hp = player.get_max_hp()
	player.mp = float(player.get_max_mp())

	var saved_map := str(d.get("map_id", "map_home"))
	if not MAP_CONFIG.has(saved_map):
		saved_map = "map_home"
	var saved_zone := int(d.get("zone", 1))
	var saved_x := float(d.get("pos_x", 360.0))
	_load_map(saved_map, saved_x, saved_zone)
	is_loading_save = false
	return true


func _update_mobile_interact_button() -> void:
	if btn_mob_interact == null:
		return
	nearby_interact_target = null
	nearby_interact_kind = ""

	for node in get_tree().get_nodes_in_group("npcs"):
		if node is Node2D and is_instance_valid(node) and node.get("player_in_range") == true:
			nearby_interact_target = node
			nearby_interact_kind = "npc"
			btn_mob_interact.text = "💬 %s" % str(node.get("npc_name"))
			btn_mob_interact.visible = true
			return

	for node in get_tree().get_nodes_in_group("home_objects"):
		if node is Node2D and is_instance_valid(node) and node.get("player_in_range") == true:
			nearby_interact_target = node
			nearby_interact_kind = "home"
			var r: String = str(node.get("home_role"))
			btn_mob_interact.text = "📦 Mở Rương" if r == "chest" else ("🍗 Ăn Gà Quay" if r == "campfire" else "🌿 Thu hoạch")
			btn_mob_interact.visible = true
			return

	for node in get_tree().get_nodes_in_group("drops"):
		if node is Node2D and is_instance_valid(node) and node.global_position.distance_to(player.global_position) <= 110.0:
			nearby_interact_target = node
			nearby_interact_kind = "drop"
			btn_mob_interact.text = "✨ Nhặt đồ"
			btn_mob_interact.visible = true
			return

	btn_mob_interact.visible = false


func _on_mobile_interact_pressed() -> void:
	if nearby_interact_target == null or not is_instance_valid(nearby_interact_target):
		return
	if nearby_interact_kind == "npc":
		nearby_interact_target.interact_requested.emit(nearby_interact_target)
	elif nearby_interact_kind == "home":
		nearby_interact_target.home_interact.emit(nearby_interact_target.get("home_role"), nearby_interact_target)
	elif nearby_interact_kind == "drop" and nearby_interact_target.has_method("collect"):
		nearby_interact_target.collect(player)
