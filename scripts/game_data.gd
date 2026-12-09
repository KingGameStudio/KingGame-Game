extends Node

# Trạng thái nhân vật đã chọn từ màn hình chọn nhân vật
static var selected_character_id: String = "knight"
static var player_name: String = "Chiến Binh"

const CHARACTERS := {
	"knight": {
		"id": "knight",
		"name": "Hiệp Sĩ",
		"role": "Công thủ toàn diện",
		"sheet": "res://assets/sprites/characters/Knight_anin.png",
		"hp": 140,
		"mp": 50,
		"atk": 22,
		"def": 4,
		"speed": 265.0,
		"attack_cd": 0.34,
		"anims": {
			"idle": {"row": 0, "count": 7, "fps": 9.0, "loop": true},
			"run": {"row": 1, "count": 7, "fps": 11.0, "loop": true},
			"attack": {"row": 4, "count": 14, "fps": 22.0, "loop": false},
			"hurt": {"row": 5, "count": 2, "fps": 10.0, "loop": false},
			"death": {"row": 6, "count": 6, "fps": 10.0, "loop": false},
		},
	},
	"thief": {
		"id": "thief",
		"name": "Sát Thủ",
		"role": "Tốc độ cao, sát thương mạnh",
		"sheet": "res://assets/sprites/characters/Thief_anim.png",
		"hp": 110,
		"mp": 65,
		"atk": 26,
		"def": 2,
		"speed": 310.0,
		"attack_cd": 0.24,
		"anims": {
			"idle": {"row": 0, "count": 8, "fps": 10.0, "loop": true},
			"run": {"row": 1, "count": 7, "fps": 12.0, "loop": true},
			"attack": {"row": 2, "count": 6, "fps": 18.0, "loop": false},
			"hurt": {"row": 4, "count": 2, "fps": 10.0, "loop": false},
			"death": {"row": 4, "count": 2, "fps": 6.0, "loop": false},
		},
	},
	"anomaly": {
		"id": "anomaly",
		"name": "Dị Nhân",
		"role": "KI dồi dào, bay lượn bền bỉ",
		"sheet": "res://assets/sprites/characters/Anomaly_anim.png",
		"hp": 120,
		"mp": 85,
		"atk": 24,
		"def": 2,
		"speed": 280.0,
		"attack_cd": 0.36,
		"anims": {
			"idle": {"row": 0, "count": 6, "fps": 9.0, "loop": true},
			"run": {"row": 1, "count": 7, "fps": 11.0, "loop": true},
			"attack": {"row": 2, "count": 6, "fps": 18.0, "loop": false},
			"hurt": {"row": 3, "count": 2, "fps": 10.0, "loop": false},
			"death": {"row": 4, "count": 6, "fps": 10.0, "loop": false},
		},
	},
	"paladin": {
		"id": "paladin",
		"name": "Kỵ Sĩ Thánh",
		"role": "Giáp dày, kiếm pháp uy lực",
		"strip_dir": "res://assets/sprites/characters/free_knight",
		"cell_w": 112.0,
		"cell_h": 96.0,
		"scale_mul": 0.48,
		"hp": 165,
		"mp": 60,
		"atk": 25,
		"def": 6,
		"speed": 275.0,
		"attack_cd": 0.38,
		"anims": {
			"idle": {"file": "IDLE.png", "count": 14, "fps": 12.0, "loop": true},
			"run": {"file": "RUN.png", "count": 8, "fps": 13.0, "loop": true},
			"attack": {"file": "ATTACK 1.png", "count": 8, "fps": 18.0, "loop": false},
			"hurt": {"file": "HURT.png", "count": 8, "fps": 14.0, "loop": false},
			"death": {"file": "DEATH.png", "count": 15, "fps": 12.0, "loop": false},
		},
	},
}

const ITEMS := {
	"hp_potion": {
		"id": "hp_potion",
		"name": "Bình Sinh Lực",
		"type": "consumable",
		"desc": "Hồi phục 50 HP ngay lập tức.",
		"heal_hp": 50,
		"price": 25,
		"sell": 10,
		"color": Color(0.95, 0.3, 0.35),
	},
	"mp_potion": {
		"id": "mp_potion",
		"name": "Bình Năng Lượng",
		"type": "consumable",
		"desc": "Hồi phục 35 MP ngay lập tức.",
		"heal_mp": 35,
		"price": 25,
		"sell": 10,
		"color": Color(0.25, 0.6, 1.0),
	},
	"senzu_bean": {
		"id": "senzu_bean",
		"name": "Linh Chi Thảo",
		"type": "consumable",
		"desc": "Thảo dược quý trồng tại nhà: Hồi đầy 100% HP và KI ngay lập tức!",
		"heal_hp": 99999,
		"heal_mp": 99999,
		"price": 80,
		"sell": 35,
		"color": Color(0.35, 0.95, 0.65),
	},
	"wood_sword": {
		"id": "wood_sword",
		"name": "Kiếm Tập Sự",
		"type": "weapon",
		"desc": "Vũ khí khởi đầu. +8 Sức đánh.",
		"atk_bonus": 8,
		"price": 60,
		"sell": 20,
		"color": Color(0.85, 0.65, 0.35),
	},
	"iron_blade": {
		"id": "iron_blade",
		"name": "Đao Thép Sáng",
		"type": "weapon",
		"desc": "Sắc bén hơn hẳn. +18 Sức đánh.",
		"atk_bonus": 18,
		"price": 140,
		"sell": 65,
		"color": Color(0.75, 0.85, 0.95),
	},
	"dragon_sword": {
		"id": "dragon_sword",
		"name": "Thánh Kiếm Rồng",
		"type": "weapon",
		"desc": "Vũ khí thần thoại. +36 Sức đánh.",
		"atk_bonus": 36,
		"price": 350,
		"sell": 160,
		"color": Color(1.0, 0.55, 0.2),
	},
	"leather_armor": {
		"id": "leather_armor",
		"name": "Giáp Da Thú",
		"type": "armor",
		"desc": "Bảo vệ cơ thể. +5 Giáp, +30 HP tối đa.",
		"def_bonus": 5,
		"hp_bonus": 30,
		"price": 130,
		"sell": 60,
		"color": Color(0.55, 0.42, 0.28),
	},
	"gold_armor": {
		"id": "gold_armor",
		"name": "Giáp Hoàng Kim",
		"type": "armor",
		"desc": "Áo giáp quý hiếm. +14 Giáp, +120 HP tối đa.",
		"def_bonus": 14,
		"hp_bonus": 120,
		"price": 320,
		"sell": 150,
		"color": Color(0.98, 0.82, 0.25),
	},
	"power_ring": {
		"id": "power_ring",
		"name": "Nhẫn Sức Mạnh",
		"type": "ring",
		"desc": "Trang sức chiến binh. +15 Sức đánh, +6% Chí mạng.",
		"atk_bonus": 15,
		"crit_bonus": 6,
		"price": 260,
		"sell": 120,
		"color": Color(0.95, 0.35, 0.65),
	},
	"angel_wings": {
		"id": "angel_wings",
		"name": "Cánh Thiên Thần",
		"type": "skin",
		"desc": "Cải trang huyền thoại. +60 HP, +8 Giáp, +45 Tốc độ.",
		"hp_bonus": 60,
		"def_bonus": 8,
		"speed_bonus": 45.0,
		"price": 400,
		"sell": 180,
		"color": Color(0.55, 0.92, 1.0),
	},
	"energy_core": {
		"id": "energy_core",
		"name": "Lõi Năng Lượng",
		"type": "material",
		"desc": "Vật phẩm rơi từ quái. Dùng đổi Đá Nâng Cấp hoặc Vàng tại Thợ Rèn.",
		"sell": 25,
		"color": Color(0.45, 0.95, 0.75),
	},
	"upgrade_stone": {
		"id": "upgrade_stone",
		"name": "Đá Nâng Cấp",
		"type": "material",
		"desc": "Dùng để cường hóa Vũ khí hoặc Áo giáp (+1, +2...).",
		"price": 45,
		"sell": 20,
		"color": Color(0.92, 0.45, 0.98),
	},
}

const SKILLS := {
	"knight": {"name": "Kiếm Khí Quét", "mp_cost": 15.0, "cooldown": 2.4},
	"thief": {"name": "Ảnh Bộ Liên Kích", "mp_cost": 18.0, "cooldown": 2.0},
	"anomaly": {"name": "Chưởng Lực KI", "mp_cost": 20.0, "cooldown": 2.2},
	"paladin": {"name": "Thánh Quang Trảm", "mp_cost": 16.0, "cooldown": 2.3},
}

const QUESTS := [
	{
		"id": "q1_dummy",
		"title": "Thử thách đầu tiên",
		"desc": "Ra Sân Tập Trước Nhà đánh bại 5 Bù Nhìn Tập Luyện.",
		"type": "kill",
		"target_count": 5,
		"reward_exp": 120,
		"reward_gold": 80,
		"reward_item": "iron_blade",
	},
	{
		"id": "q2_core",
		"title": "Thu thập Lõi Năng Lượng",
		"desc": "Tiêu diệt thêm 8 Quái Rừng để rèn giáp.",
		"type": "kill",
		"target_count": 8,
		"reward_exp": 220,
		"reward_gold": 150,
		"reward_item": "leather_armor",
	},
	{
		"id": "q3_cave",
		"title": "Chinh phục Hang Bóng Tối",
		"desc": "Đi qua cổng bên phải để diệt 5 Ma Ám trong Hang Bóng Tối.",
		"type": "kill",
		"target_count": 5,
		"reward_exp": 450,
		"reward_gold": 300,
		"reward_item": "mp_potion",
	},
	{
		"id": "q4_forest",
		"title": "Thám hiểm Rừng Xanh Cổ Thụ",
		"desc": "Tiến vào Rừng Xanh Cổ Thụ (Map 3) và tiêu diệt 8 quái vật.",
		"type": "kill",
		"target_count": 8,
		"reward_exp": 850,
		"reward_gold": 420,
		"reward_item": "senzu_bean",
	},
	{
		"id": "q5_mist",
		"title": "Thanh tẩy Rừng Sương Mù",
		"desc": "Tiêu diệt 10 quái vật tại các vùng rừng sâu (Map 4-7).",
		"type": "kill",
		"target_count": 10,
		"reward_exp": 1800,
		"reward_gold": 750,
		"reward_item": "power_ring",
	},
	{
		"id": "q6_tower",
		"title": "Chinh phục Đỉnh Tháp Sao Đêm",
		"desc": "Tiêu diệt 12 quái vật tinh nhuệ trên hành trình tới Map 12.",
		"type": "kill",
		"target_count": 12,
		"reward_exp": 4000,
		"reward_gold": 1500,
		"reward_item": "dragon_sword",
	},
]


static func get_character_scale(char_id: String) -> float:
	var cfg: Dictionary = CHARACTERS.get(char_id, CHARACTERS["knight"])
	return float(cfg.get("scale_mul", 1.0))


static func build_character_frames(char_id: String) -> SpriteFrames:
	var cfg: Dictionary = CHARACTERS.get(char_id, CHARACTERS["knight"])
	var frames := SpriteFrames.new()
	var anims: Dictionary = cfg["anims"]
	var cell_w: float = float(cfg.get("cell_w", 48.0))
	var cell_h: float = float(cfg.get("cell_h", 32.0))
	var single_tex: Texture2D = null
	if cfg.has("sheet"):
		single_tex = load(cfg["sheet"])

	for anim_name in anims:
		var info: Dictionary = anims[anim_name]
		frames.add_animation(anim_name)
		frames.set_animation_speed(anim_name, float(info["fps"]))
		frames.set_animation_loop(anim_name, bool(info["loop"]))
		var count: int = int(info["count"])
		var row: int = int(info.get("row", 0))
		var tex: Texture2D = single_tex
		if info.has("file"):
			tex = load("%s/%s" % [cfg["strip_dir"], info["file"]])
		for c in range(count):
			var atlas := AtlasTexture.new()
			atlas.atlas = tex
			atlas.region = Rect2(float(c) * cell_w, float(row) * cell_h, cell_w, cell_h)
			frames.add_frame(anim_name, atlas)

	return frames
