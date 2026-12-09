extends CharacterBody2D

signal stats_changed
signal inventory_changed
signal died
signal spawn_floating_text(pos: Vector2, text: String, color: Color)

const GAME_DATA := preload("res://scripts/game_data.gd")

@export var move_speed: float = 270.0
@export var jump_velocity: float = -440.0
@export var fly_force: float = -680.0
@export var gravity: float = 1150.0

var base_max_hp: int = 120
var base_max_mp: int = 60
var base_atk: int = 20
var base_def: int = 2

var hp: int = 120
var mp: float = 60.0
var level: int = 1
var exp: int = 0
var exp_to_next: int = 100
var gold: int = 50
var power: int = 1200
var potential: int = 500
var crit_chance: int = 5
var pk_enabled: bool = false
var pk_flag_color: int = 0
var clan_name: String = "Chiến Binh Z"
var clan_level: int = 1
var clan_points: int = 0
var clan_members: Array[Dictionary] = []
var stat_upgrades := {"hp": 0, "mp": 0, "atk": 0, "def": 0, "crit": 0}
var equip_levels := {"weapon": 0, "armor": 0}

# Hành trang & Rương đồ ở nhà
const CHEST_CAPACITY: int = 15
var inventory: Array[Dictionary] = []
var chest_inventory: Array[Dictionary] = []
var equipped := {
	"weapon": "",
	"armor": "",
	"ring": "",
	"skin": "",
}

var facing_sign: float = 1.0
var is_dead: bool = false
var is_attacking: bool = false
var is_hurting: bool = false
var auto_target: Node2D = null
var auto_action: String = ""
var focus_target: Node2D = null
var focus_action: String = ""
var has_click_move: bool = false
var click_move_pos: Vector2 = Vector2.ZERO
var mobile_dir_x: float = 0.0
var mobile_dir_y: float = 0.0
var mobile_jump_held: bool = false
var is_flying: bool = false
var fly_aura: Polygon2D = null
var attack_cooldown: float = 0.0
var attack_cd_max: float = 0.34
var skill_cooldown: float = 0.0
var skill_cd_max: float = 2.4
var invuln_timer: float = 0.0
var hit_enemies_this_swing: Array[Node] = []

@onready var sprite_root: Node2D = $SpriteRoot
@onready var anim_sprite: AnimatedSprite2D = $SpriteRoot/AnimatedSprite2D
@onready var attack_pivot: Node2D = $AttackPivot
@onready var melee_hitbox: Area2D = $AttackPivot/MeleeHitbox


func _ready() -> void:
	var cfg: Dictionary = GAME_DATA.CHARACTERS.get(GAME_DATA.selected_character_id, GAME_DATA.CHARACTERS["knight"])
	base_max_hp = int(cfg["hp"])
	base_max_mp = int(cfg["mp"])
	base_atk = int(cfg["atk"])
	base_def = int(cfg["def"])
	move_speed = float(cfg["speed"])
	attack_cd_max = float(cfg.get("attack_cd", 0.34))
	skill_cd_max = float(GAME_DATA.SKILLS.get(GAME_DATA.selected_character_id, GAME_DATA.SKILLS["knight"])["cooldown"])

	anim_sprite.sprite_frames = GAME_DATA.build_character_frames(GAME_DATA.selected_character_id)
	anim_sprite.scale = Vector2.ONE * (3.8 * GAME_DATA.get_character_scale(GAME_DATA.selected_character_id))
	anim_sprite.animation_finished.connect(_on_animation_finished)
	melee_hitbox.body_entered.connect(_on_melee_body_entered)

	# Tặng đồ khởi đầu trong hành trang
	add_item("hp_potion", 3)
	add_item("mp_potion", 2)
	add_item("wood_sword", 1)
	add_item("upgrade_stone", 2)
	hp = get_max_hp()
	mp = float(get_max_mp())
	stats_changed.emit()
	inventory_changed.emit()
	_create_fly_aura()
	anim_sprite.play("idle")


func _create_fly_aura() -> void:
	fly_aura = Polygon2D.new()
	fly_aura.color = Color(0.4, 0.85, 1.0, 0.55)
	fly_aura.polygon = PackedVector2Array([
		Vector2(-18, 22), Vector2(0, 16), Vector2(18, 22),
		Vector2(10, 29), Vector2(-10, 29)
	])
	fly_aura.visible = false
	sprite_root.add_child(fly_aura)


func _on_animation_finished() -> void:
	if anim_sprite.animation == "attack":
		is_attacking = false
	elif anim_sprite.animation == "hurt":
		is_hurting = false


func get_clan_buff_pct() -> int:
	return (clan_level - 1) * 5


func get_max_hp() -> int:
	var bonus := 0
	if equipped["armor"] != "":
		bonus += GAME_DATA.ITEMS[equipped["armor"]].get("hp_bonus", 0)
		bonus += int(equip_levels["armor"]) * 15
	if equipped.get("ring", "") != "":
		bonus += GAME_DATA.ITEMS[equipped["ring"]].get("hp_bonus", 0)
	if equipped.get("skin", "") != "":
		bonus += GAME_DATA.ITEMS[equipped["skin"]].get("hp_bonus", 0)
	var total := base_max_hp + bonus
	var buff := get_clan_buff_pct()
	if buff > 0:
		total = int(total * (1.0 + buff / 100.0))
	return total


func get_max_mp() -> int:
	return base_max_mp


func get_total_atk() -> int:
	var bonus := 0
	if equipped["weapon"] != "":
		bonus += GAME_DATA.ITEMS[equipped["weapon"]].get("atk_bonus", 0)
		bonus += int(equip_levels["weapon"]) * 4
	if equipped.get("ring", "") != "":
		bonus += GAME_DATA.ITEMS[equipped["ring"]].get("atk_bonus", 0)
	if equipped.get("skin", "") != "":
		bonus += GAME_DATA.ITEMS[equipped["skin"]].get("atk_bonus", 0)
	var total := base_atk + bonus
	var buff := get_clan_buff_pct()
	if buff > 0:
		total = int(total * (1.0 + buff / 100.0))
	return total


func get_total_def() -> int:
	var bonus := 0
	if equipped["armor"] != "":
		bonus += GAME_DATA.ITEMS[equipped["armor"]].get("def_bonus", 0)
		bonus += int(equip_levels["armor"]) * 2
	if equipped.get("skin", "") != "":
		bonus += GAME_DATA.ITEMS[equipped["skin"]].get("def_bonus", 0)
	return base_def + bonus


func get_total_speed() -> float:
	var bonus := 0.0
	if equipped.get("skin", "") != "":
		bonus += float(GAME_DATA.ITEMS[equipped["skin"]].get("speed_bonus", 0.0))
	return move_speed + bonus


func get_total_crit() -> int:
	var bonus := 0
	if equipped.get("ring", "") != "":
		bonus += int(GAME_DATA.ITEMS[equipped["ring"]].get("crit_bonus", 0))
	return mini(75, crit_chance + bonus)


func _unhandled_input(event: InputEvent) -> void:
	if is_dead:
		return
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		var mouse_world: Vector2 = get_global_mouse_position()
		var hit_node: Node2D = null
		var hit_action: String = ""

		var clicked_enemy: Node2D = _find_node_at_point("enemies", mouse_world, 68.0)
		if clicked_enemy != null and clicked_enemy.hp > 0:
			hit_node = clicked_enemy
			hit_action = "attack"
		else:
			var clicked_npc: Node2D = _find_node_at_point("npcs", mouse_world, 72.0)
			if clicked_npc != null:
				hit_node = clicked_npc
				hit_action = "npc"
			else:
				var clicked_home: Node2D = _find_node_at_point("home_objects", mouse_world, 72.0)
				if clicked_home != null:
					hit_node = clicked_home
					hit_action = "home"
				else:
					var clicked_other: Node2D = _find_node_at_point("other_players", mouse_world, 68.0)
					if clicked_other != null and clicked_other.hp > 0:
						hit_node = clicked_other
						hit_action = "player"
					else:
						var clicked_drop: Node2D = _find_node_at_point("drops", mouse_world, 72.0)
						if clicked_drop != null:
							if global_position.distance_to(clicked_drop.global_position) <= 90.0 and clicked_drop.has_method("collect"):
								clicked_drop.collect(self)
								return
							hit_node = clicked_drop
							hit_action = "pickup"

		if hit_node != null:
			focus_target = hit_node
			focus_action = hit_action
			has_click_move = false
			if hit_action in ["pickup", "npc", "home", "player"] or event.double_click:
				auto_target = hit_node
				auto_action = hit_action
				var msg: String = "Khóa mục tiêu!" if hit_action == "attack" else ("Đi tới..." if hit_action in ["npc", "home", "player"] else "Nhặt đồ...")
				var col: Color = Color(1.0, 0.85, 0.25) if hit_action == "attack" else (Color(0.55, 0.9, 1.0) if hit_action in ["npc", "home", "player"] else Color(0.55, 1.0, 0.75))
				spawn_floating_text.emit(hit_node.global_position + Vector2(0, -40), msg, col)
			return

		if event.double_click:
			has_click_move = false
			if auto_target != null:
				auto_target = null
				auto_action = ""
				spawn_floating_text.emit(global_position + Vector2(0, -42), "Hủy tự động", Color(1.0, 0.65, 0.4))
		else:
			auto_target = null
			auto_action = ""
			click_move_pos = Vector2(clampf(mouse_world.x, 32.0, 2168.0), mouse_world.y)
			has_click_move = true


func _physics_process(delta: float) -> void:
	if not is_instance_valid(focus_target):
		focus_target = null
		focus_action = ""
	if not is_instance_valid(auto_target):
		auto_target = null
		auto_action = ""

	if is_dead:
		return

	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	skill_cooldown = maxf(0.0, skill_cooldown - delta)
	invuln_timer = maxf(0.0, invuln_timer - delta)

	# Tự hồi KI/MP nhẹ (khi không đang bay)
	var max_mp := get_max_mp()
	if not is_flying and mp < max_mp:
		mp = minf(float(max_mp), mp + 6.0 * delta)
		stats_changed.emit()

	var dir_x := Input.get_axis("move_left", "move_right")
	if dir_x == 0.0:
		dir_x = mobile_dir_x
	var dir_y := 0.0
	if Input.is_action_pressed("jump") or mobile_jump_held:
		dir_y -= 1.0
	if Input.is_action_pressed("move_down") or mobile_dir_y > 0.35:
		dir_y += 1.0

	# Kích hoạt bay lượn kiểu NRO khi nhấn nhảy trên không hoặc giữ lên
	if (Input.is_action_just_pressed("jump") or (mobile_jump_held and is_on_floor())) and is_on_floor():
		velocity.y = jump_velocity
	elif dir_y < 0.0 and not is_on_floor() and mp > 1.0:
		is_flying = true

	if is_on_floor() and dir_y >= 0.0:
		is_flying = false
	if mp <= 1.0:
		is_flying = false

	# Trọng lực hoặc bay lơ lửng & rơi xuống tự nhiên kiểu NRO
	if is_flying:
		if dir_y < 0.0:
			velocity.y = move_toward(velocity.y, -280.0, 1500.0 * delta)
			mp = maxf(0.0, mp - 6.0 * delta)
		elif dir_y > 0.0:
			velocity.y = minf(velocity.y + gravity * 1.65 * delta, 680.0)
		elif dir_x != 0.0 or has_click_move:
			velocity.y = move_toward(velocity.y, 40.0, 480.0 * delta)
			mp = maxf(0.0, mp - 2.2 * delta)
		else:
			velocity.y = minf(velocity.y + gravity * 0.42 * delta, 250.0)
			mp = maxf(0.0, mp - 1.0 * delta)
		stats_changed.emit()
	elif not is_on_floor():
		velocity.y = minf(velocity.y + gravity * delta, 720.0)

	var active_speed: float = get_total_speed() * (1.15 if is_flying else 1.0)
	if dir_x != 0.0:
		auto_target = null
		auto_action = ""
		has_click_move = false
		facing_sign = signf(dir_x)
		sprite_root.scale.x = facing_sign
		attack_pivot.scale.x = facing_sign
		velocity.x = dir_x * active_speed
	elif auto_target != null:
		dir_x = _process_auto_target(delta)
	elif has_click_move:
		dir_x = _process_click_move(delta)
	else:
		velocity.x = move_toward(velocity.x, 0.0, active_speed * 10.0 * delta)

	move_and_slide()
	global_position.x = clampf(global_position.x, 32.0, 2168.0)
	global_position.y = clampf(global_position.y, 64.0, 700.0)

	if fly_aura != null:
		var show_aura: bool = is_flying and not is_on_floor()
		fly_aura.visible = show_aura
		if show_aura:
			var pulse: float = 0.88 + sin(Time.get_ticks_msec() * 0.018) * 0.16
			fly_aura.scale = Vector2(pulse, 1.0 + (pulse - 0.88) * 1.4)
			fly_aura.modulate.a = 0.85 if dir_y <= 0.0 else 0.45

	var target_tilt: float = 0.0
	if not is_on_floor():
		if is_flying and absf(velocity.x) > 30.0:
			target_tilt = deg_to_rad(facing_sign * 13.0)
		elif velocity.y < -60.0:
			target_tilt = deg_to_rad(-facing_sign * 5.0)
		elif velocity.y > 180.0:
			target_tilt = deg_to_rad(facing_sign * 4.0)
	sprite_root.rotation = lerp_angle(sprite_root.rotation, target_tilt, minf(1.0, 12.0 * delta))

	if Input.is_action_just_pressed("attack"):
		trigger_focus_or_attack()
	elif Input.is_action_just_pressed("skill"):
		perform_class_skill()
	elif Input.is_action_just_pressed("quick_heal"):
		use_item_by_id("hp_potion")

	_update_animation(dir_x)


func _process_auto_target(delta: float) -> float:
	if auto_target == null or not is_instance_valid(auto_target):
		auto_target = null
		auto_action = ""
		velocity.x = move_toward(velocity.x, 0.0, move_speed * 10.0 * delta)
		return 0.0

	if (auto_action == "attack" or auto_action == "player") and auto_target.hp <= 0:
		auto_target = null
		auto_action = ""
		velocity.x = move_toward(velocity.x, 0.0, move_speed * 10.0 * delta)
		return 0.0

	var dx: float = auto_target.global_position.x - global_position.x
	var dy: float = auto_target.global_position.y - global_position.y
	if absf(dx) > 4.0:
		facing_sign = signf(dx)
		sprite_root.scale.x = facing_sign
		attack_pivot.scale.x = facing_sign

	var stop_dist: float = 46.0 if (auto_action == "attack" or (auto_action == "player" and pk_enabled)) else (44.0 if (auto_action in ["npc", "home", "player"]) else 14.0)

	if absf(dx) > stop_dist:
		velocity.x = facing_sign * move_speed
		return facing_sign

	velocity.x = move_toward(velocity.x, 0.0, move_speed * 10.0 * delta)
	if auto_action == "attack" or (auto_action == "player" and pk_enabled):
		if dy < -45.0 and is_on_floor():
			velocity.y = jump_velocity
		elif absf(dy) <= 64.0 and attack_cooldown <= 0.0:
			_perform_melee_attack()
	elif auto_action == "player":
		var other_ref := auto_target
		auto_target = null
		auto_action = ""
		other_ref.trade_requested.emit(other_ref)
	elif auto_action == "npc":
		var npc_ref := auto_target
		auto_target = null
		auto_action = ""
		npc_ref.interact_requested.emit(npc_ref)
	elif auto_action == "home":
		var home_ref := auto_target
		auto_target = null
		auto_action = ""
		home_ref.home_interact.emit(home_ref.home_role, home_ref)
	elif auto_action == "pickup":
		if dy < -45.0:
			if is_on_floor():
				velocity.y = jump_velocity
			elif mp > 1.0:
				is_flying = true
				velocity.y = -240.0
		elif dy > 48.0:
			if is_flying:
				velocity.y = 320.0
		elif absf(dy) <= 56.0 and absf(dx) <= 36.0:
			var drop_ref := auto_target
			auto_target = null
			auto_action = ""
			if drop_ref.has_method("collect"):
				drop_ref.collect(self)

	return 0.0


func _process_click_move(delta: float) -> float:
	var dx: float = click_move_pos.x - global_position.x
	var dy: float = click_move_pos.y - global_position.y

	if dy < -35.0 and mp > 1.0:
		if is_on_floor():
			velocity.y = jump_velocity
		else:
			is_flying = true
			velocity.y = -240.0
	elif is_flying and absf(dy) > 16.0:
		velocity.y = signf(dy) * 240.0
	elif is_flying:
		velocity.y = move_toward(velocity.y, 0.0, 1200.0 * delta)

	var active_speed: float = get_total_speed() * (1.15 if is_flying else 1.0)
	if absf(dx) > 10.0:
		facing_sign = signf(dx)
		sprite_root.scale.x = facing_sign
		attack_pivot.scale.x = facing_sign
		velocity.x = facing_sign * active_speed
		return facing_sign

	velocity.x = move_toward(velocity.x, 0.0, active_speed * 10.0 * delta)
	if (not is_flying and dy >= -35.0) or absf(dy) <= 16.0 or mp <= 1.0:
		has_click_move = false
	return 0.0


func _find_node_at_point(group_name: String, world_pos: Vector2, max_radius: float) -> Node2D:
	var best: Node2D = null
	var best_dist: float = max_radius * max_radius
	for node in get_tree().get_nodes_in_group(group_name):
		if node is Node2D and is_instance_valid(node):
			if group_name == "enemies" and node.hp <= 0:
				continue
			var d: float = world_pos.distance_squared_to(node.global_position)
			if d <= best_dist:
				best_dist = d
				best = node
	return best


func cycle_focus_target() -> void:
	if is_dead:
		return
	var candidates: Array[Dictionary] = []
	for node in get_tree().get_nodes_in_group("enemies"):
		if node is Node2D and is_instance_valid(node) and node.hp > 0:
			candidates.append({"node": node, "action": "attack"})
	for node in get_tree().get_nodes_in_group("npcs"):
		if node is Node2D and is_instance_valid(node):
			candidates.append({"node": node, "action": "npc"})
	for node in get_tree().get_nodes_in_group("other_players"):
		if node is Node2D and is_instance_valid(node) and node.hp > 0:
			candidates.append({"node": node, "action": "player"})
	for node in get_tree().get_nodes_in_group("drops"):
		if node is Node2D and is_instance_valid(node):
			candidates.append({"node": node, "action": "pickup"})

	if candidates.is_empty():
		focus_target = null
		focus_action = ""
		spawn_floating_text.emit(global_position + Vector2(0, -42), "Không có mục tiêu", Color(0.8, 0.8, 0.8))
		return

	candidates.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var da: float = global_position.distance_squared_to(a["node"].global_position)
		var db: float = global_position.distance_squared_to(b["node"].global_position)
		return da < db
	)

	var next_idx: int = 0
	if focus_target != null and is_instance_valid(focus_target):
		for i in candidates.size():
			if candidates[i]["node"] == focus_target:
				next_idx = (i + 1) % candidates.size()
				break

	focus_target = candidates[next_idx]["node"]
	focus_action = candidates[next_idx]["action"]


func trigger_focus_or_attack() -> void:
	if is_dead:
		return
	if focus_target != null and is_instance_valid(focus_target):
		if focus_action == "attack" and focus_target.hp <= 0:
			focus_target = null
			focus_action = ""
		else:
			var dx: float = absf(focus_target.global_position.x - global_position.x)
			if focus_action == "npc" or focus_action == "pickup" or dx > 52.0:
				auto_target = focus_target
				auto_action = focus_action
				has_click_move = false
				return
	if attack_cooldown <= 0.0:
		_perform_melee_attack()


func _update_animation(dir_x: float) -> void:
	if is_dead or is_attacking or is_hurting:
		return
	if not is_on_floor():
		if anim_sprite.animation != "idle":
			anim_sprite.play("idle")
		anim_sprite.speed_scale = 0.65 if is_flying else 0.45
	elif absf(dir_x) > 0.05:
		anim_sprite.speed_scale = 1.0
		if anim_sprite.animation != "run":
			anim_sprite.play("run")
	else:
		anim_sprite.speed_scale = 1.0
		if anim_sprite.animation != "idle":
			anim_sprite.play("idle")


func _perform_melee_attack() -> void:
	attack_cooldown = attack_cd_max
	is_attacking = true
	hit_enemies_this_swing.clear()
	anim_sprite.play("attack")

	await get_tree().create_timer(0.18).timeout
	if is_dead or not is_instance_valid(melee_hitbox):
		return
	melee_hitbox.monitoring = true
	await get_tree().create_timer(0.16).timeout
	if is_instance_valid(melee_hitbox):
		melee_hitbox.monitoring = false


func _on_melee_body_entered(body: Node2D) -> void:
	if body in hit_enemies_this_swing:
		return
	if body.is_in_group("other_players") and not pk_enabled:
		return
	if body.has_method("take_damage"):
		hit_enemies_this_swing.append(body)
		_deal_damage_to(body, 1.0)


func _deal_damage_to(body: Node2D, mult: float) -> void:
	var dmg: int = int(round(float(get_total_atk()) * mult))
	var is_crit: bool = (randi() % 100) < get_total_crit()
	if is_crit:
		dmg = int(round(float(dmg) * 1.75))
	var knock := Vector2(facing_sign * 210.0, -90.0)
	body.take_damage(dmg, knock)
	if is_crit:
		spawn_floating_text.emit(body.global_position + Vector2(0, -52), "CHÍ MẠNG -%d!" % dmg, Color(1.0, 0.85, 0.15))
	gain_power(8, 12)


func perform_class_skill() -> void:
	if is_dead or skill_cooldown > 0.0:
		return
	var char_id: String = GAME_DATA.selected_character_id
	var sk: Dictionary = GAME_DATA.SKILLS.get(char_id, GAME_DATA.SKILLS["knight"])
	var cost: float = float(sk["mp_cost"])
	if mp < cost:
		spawn_floating_text.emit(global_position + Vector2(0, -36), "Không đủ KI!", Color(0.45, 0.75, 1.0))
		return
	mp -= cost
	skill_cooldown = float(sk["cooldown"])
	stats_changed.emit()

	is_attacking = true
	anim_sprite.play("attack")
	spawn_floating_text.emit(global_position + Vector2(0, -48), sk["name"] + "!", Color(0.35, 0.95, 1.0))

	var reach: float = 135.0
	var mult: float = 1.85
	if char_id == "thief":
		velocity.x = facing_sign * move_speed * 2.2
		reach = 115.0
		mult = 2.1
	elif char_id == "anomaly":
		reach = 280.0
		mult = 1.9

	var hit_any: bool = false
	for node in get_tree().get_nodes_in_group("enemies"):
		if node is Node2D and is_instance_valid(node) and node.hp > 0:
			var dx: float = node.global_position.x - global_position.x
			var dy: float = absf(node.global_position.y - global_position.y)
			if signf(dx) == facing_sign or absf(dx) <= 40.0:
				if absf(dx) <= reach and dy <= 90.0:
					_deal_damage_to(node, mult)
					hit_any = true
	if pk_enabled:
		for node in get_tree().get_nodes_in_group("other_players"):
			if node is Node2D and is_instance_valid(node) and node.hp > 0:
				var dx: float = node.global_position.x - global_position.x
				var dy: float = absf(node.global_position.y - global_position.y)
				if absf(dx) <= reach and dy <= 90.0:
					_deal_damage_to(node, mult)
					hit_any = true
	if not hit_any and char_id == "anomaly":
		spawn_floating_text.emit(global_position + Vector2(facing_sign * 90.0, -24), "✦ CHƯỞNG KI ✦", Color(0.35, 0.95, 1.0))


func take_damage(amount: int) -> void:
	if is_dead or invuln_timer > 0.0:
		return

	var reduced := maxi(1, amount - get_total_def())
	hp = maxi(0, hp - reduced)
	invuln_timer = 0.6
	spawn_floating_text.emit(global_position + Vector2(0, -32), "-%d" % reduced, Color(1.0, 0.32, 0.32))
	stats_changed.emit()

	var tween := create_tween()
	anim_sprite.modulate = Color(1.0, 0.4, 0.4)
	tween.tween_property(anim_sprite, "modulate", Color.WHITE, 0.22)

	if hp <= 0:
		is_dead = true
		is_attacking = false
		is_hurting = false
		anim_sprite.play("death")
		died.emit()
	elif not is_attacking:
		is_hurting = true
		anim_sprite.play("hurt")


func gain_exp(amount: int) -> void:
	if is_dead:
		return
	exp += amount
	while exp >= exp_to_next:
		exp -= exp_to_next
		level += 1
		exp_to_next = int(exp_to_next * 1.35)
		base_max_hp += 25
		base_max_mp += 12
		base_atk += 5
		base_def += 1
		hp = get_max_hp()
		mp = float(get_max_mp())
		spawn_floating_text.emit(global_position + Vector2(0, -45), "LÊN CẤP %d!" % level, Color(1.0, 0.9, 0.25))
	stats_changed.emit()


func gain_power(power_amt: int, potential_amt: int) -> void:
	if is_dead:
		return
	power += power_amt
	potential += potential_amt
	stats_changed.emit()


func get_upgrade_cost(stat_key: String) -> int:
	var count: int = int(stat_upgrades.get(stat_key, 0))
	match stat_key:
		"hp", "mp": return 100 + count * 50
		"atk", "def": return 120 + count * 60
		"crit": return 250 + count * 150
		_: return 100


func upgrade_stat(stat_key: String) -> bool:
	var cost: int = get_upgrade_cost(stat_key)
	if potential < cost:
		spawn_floating_text.emit(global_position + Vector2(0, -38), "Thiếu Tiềm năng!", Color(1.0, 0.45, 0.35))
		return false
	if stat_key == "crit" and crit_chance >= 60:
		return false

	potential -= cost
	stat_upgrades[stat_key] = int(stat_upgrades.get(stat_key, 0)) + 1
	match stat_key:
		"hp":
			base_max_hp += 20
			hp = mini(get_max_hp(), hp + 20)
		"mp":
			base_max_mp += 15
			mp = minf(float(get_max_mp()), mp + 15.0)
		"atk":
			base_atk += 3
		"def":
			base_def += 1
		"crit":
			crit_chance = mini(60, crit_chance + 1)
	stats_changed.emit()
	return true


func get_item_count(item_id: String) -> int:
	for slot in inventory:
		if slot["id"] == item_id:
			return int(slot["qty"])
	return 0


func consume_item_by_id(item_id: String, qty: int) -> bool:
	for i in inventory.size():
		if inventory[i]["id"] == item_id and int(inventory[i]["qty"]) >= qty:
			inventory[i]["qty"] -= qty
			if inventory[i]["qty"] <= 0:
				inventory.remove_at(i)
			inventory_changed.emit()
			return true
	return false


func upgrade_equipment(slot_type: String) -> Dictionary:
	if equipped.get(slot_type, "") == "":
		return {"ok": false, "msg": "Chưa mặc trang bị ở ô này!"}
	var lvl: int = int(equip_levels.get(slot_type, 0))
	var stone_need: int = 1 + int(lvl / 2)
	var gold_need: int = 50 + lvl * 40
	if get_item_count("upgrade_stone") < stone_need:
		return {"ok": false, "msg": "Cần %d Đá Nâng Cấp!" % stone_need}
	if gold < gold_need:
		return {"ok": false, "msg": "Cần %d Vàng!" % gold_need}

	consume_item_by_id("upgrade_stone", stone_need)
	gold -= gold_need
	var rate: int = maxi(35, 95 - lvl * 10)
	if (randi() % 100) < rate:
		equip_levels[slot_type] = lvl + 1
		stats_changed.emit()
		inventory_changed.emit()
		spawn_floating_text.emit(global_position + Vector2(0, -45), "CƯỜNG HÓA +%d THÀNH CÔNG!" % (lvl + 1), Color(1.0, 0.9, 0.2))
		return {"ok": true, "msg": "Thành công lên +%d!" % (lvl + 1)}
	else:
		stats_changed.emit()
		inventory_changed.emit()
		spawn_floating_text.emit(global_position + Vector2(0, -45), "Cường hóa thất bại!", Color(1.0, 0.45, 0.35))
		return {"ok": false, "msg": "Thất bại! (Tỉ lệ %d%%)" % rate}


func add_gold(amount: int) -> void:
	gold += amount
	stats_changed.emit()


func add_item(item_id: String, qty: int = 1) -> void:
	if not GAME_DATA.ITEMS.has(item_id):
		return
	for slot in inventory:
		if slot["id"] == item_id:
			slot["qty"] += qty
			inventory_changed.emit()
			return
	inventory.append({"id": item_id, "qty": qty})
	inventory_changed.emit()


func use_item_by_id(item_id: String) -> void:
	for i in inventory.size():
		if inventory[i]["id"] == item_id:
			use_inventory_index(i)
			return


func use_inventory_index(idx: int) -> void:
	if idx < 0 or idx >= inventory.size():
		return
	var slot := inventory[idx]
	var item_id: String = slot["id"]
	var data: Dictionary = GAME_DATA.ITEMS[item_id]
	var item_type: String = data["type"]

	if item_type == "consumable":
		if data.has("heal_hp"):
			hp = mini(get_max_hp(), hp + int(data["heal_hp"]))
			spawn_floating_text.emit(global_position + Vector2(0, -34), "+%d HP" % data["heal_hp"], Color(0.35, 1.0, 0.45))
		if data.has("heal_mp"):
			mp = minf(float(get_max_mp()), mp + float(data["heal_mp"]))
			spawn_floating_text.emit(global_position + Vector2(0, -34), "+%d MP" % data["heal_mp"], Color(0.4, 0.8, 1.0))
		slot["qty"] -= 1
		if slot["qty"] <= 0:
			inventory.remove_at(idx)
	elif item_type == "weapon" or item_type == "armor" or item_type == "ring" or item_type == "skin":
		var prev_id: String = equipped.get(item_type, "")
		equipped[item_type] = item_id
		slot["qty"] -= 1
		if slot["qty"] <= 0:
			inventory.remove_at(idx)
		if prev_id != "":
			add_item(prev_id, 1)
		hp = mini(hp, get_max_hp())
		spawn_floating_text.emit(global_position + Vector2(0, -34), "Đã mặc: %s" % data["name"], Color(1.0, 0.9, 0.4))
	else:
		spawn_floating_text.emit(global_position + Vector2(0, -34), "Nguyên liệu nâng cấp / đổi thưởng", Color(0.8, 0.9, 1.0))

	stats_changed.emit()
	inventory_changed.emit()


func sell_inventory_index(idx: int) -> void:
	if idx < 0 or idx >= inventory.size():
		return
	var slot := inventory[idx]
	var item_id: String = slot["id"]
	var data: Dictionary = GAME_DATA.ITEMS.get(item_id, {})
	var sell_price: int = int(data.get("sell", 10))
	slot["qty"] -= 1
	if slot["qty"] <= 0:
		inventory.remove_at(idx)
	gold += sell_price
	spawn_floating_text.emit(global_position + Vector2(0, -34), "+%d Vàng (Bán %s)" % [sell_price, data.get("name", "đồ")], Color(1.0, 0.88, 0.3))
	stats_changed.emit()
	inventory_changed.emit()


func sort_inventory() -> void:
	var order := {"weapon": 0, "armor": 1, "ring": 2, "skin": 3, "consumable": 4, "material": 5}
	inventory.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		var ta: String = str(GAME_DATA.ITEMS.get(a["id"], {}).get("type", "material"))
		var tb: String = str(GAME_DATA.ITEMS.get(b["id"], {}).get("type", "material"))
		var oa: int = int(order.get(ta, 9))
		var ob: int = int(order.get(tb, 9))
		if oa == ob:
			return str(a["id"]) < str(b["id"])
		return oa < ob
	)
	inventory_changed.emit()


func unequip_slot(slot_type: String) -> void:
	if not equipped.has(slot_type):
		return
	var item_id: String = equipped[slot_type]
	if item_id == "":
		return
	equipped[slot_type] = ""
	add_item(item_id, 1)
	hp = mini(hp, get_max_hp())
	var data: Dictionary = GAME_DATA.ITEMS[item_id]
	spawn_floating_text.emit(global_position + Vector2(0, -34), "Đã tháo: %s" % data["name"], Color(0.85, 0.9, 1.0))
	stats_changed.emit()
	inventory_changed.emit()


func deposit_to_chest(inv_idx: int) -> bool:
	if inv_idx < 0 or inv_idx >= inventory.size():
		return false
	var slot := inventory[inv_idx]
	var item_id: String = slot["id"]
	for c in chest_inventory:
		if c["id"] == item_id:
			c["qty"] += int(slot["qty"])
			inventory.remove_at(inv_idx)
			inventory_changed.emit()
			return true
	if chest_inventory.size() >= CHEST_CAPACITY:
		spawn_floating_text.emit(global_position + Vector2(0, -40), "Rương đồ đã đầy (%d/%d)!" % [chest_inventory.size(), CHEST_CAPACITY], Color(1.0, 0.45, 0.4))
		return false
	chest_inventory.append({"id": item_id, "qty": int(slot["qty"])})
	inventory.remove_at(inv_idx)
	inventory_changed.emit()
	return true


func withdraw_from_chest(chest_idx: int) -> bool:
	if chest_idx < 0 or chest_idx >= chest_inventory.size():
		return false
	var slot := chest_inventory[chest_idx]
	var item_id: String = slot["id"]
	var qty: int = int(slot["qty"])
	add_item(item_id, qty)
	chest_inventory.remove_at(chest_idx)
	inventory_changed.emit()
	return true
