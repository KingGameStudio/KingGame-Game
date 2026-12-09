extends CharacterBody2D

signal defeated(exp_reward: int, gold_reward: int, drop_pos: Vector2)
signal spawn_floating_text(pos: Vector2, text: String, color: Color)

const DUMMY_TEX := preload("res://assets/sprites/monsters/training_dummy/dummy.png")

const GHOSTY_TEX := {
	"idle": [preload("res://assets/sprites/ghosty/Ghost_idle_smallerCanv.png"), 7, 8.0, true],
	"walk": [preload("res://assets/sprites/ghosty/Ghost_walk_smallerCanv.png"), 5, 8.0, true],
	"chase": [preload("res://assets/sprites/ghosty/Ghost_walk_faster_smallerCanv.png"), 5, 12.0, true],
	"attack": [preload("res://assets/sprites/ghosty/Ghost_attack1_smallerCanv.png"), 10, 15.0, false],
	"hurt": [preload("res://assets/sprites/ghosty/Ghost_hurt_smallerCanv.png"), 6, 14.0, false],
	"death": [preload("res://assets/sprites/ghosty/Ghost_death_smallerCanv.png"), 12, 13.0, false],
}

const MONSTER_SHEETS := {
	"goblin": {
		"name": "Goblin",
		"flying": false,
		"idle": [preload("res://assets/sprites/monsters/goblin/Idle.png"), 4, 8.0, true],
		"walk": [preload("res://assets/sprites/monsters/goblin/Run.png"), 8, 10.0, true],
		"chase": [preload("res://assets/sprites/monsters/goblin/Run.png"), 8, 14.0, true],
		"attack": [preload("res://assets/sprites/monsters/goblin/Attack.png"), 8, 16.0, false],
		"hurt": [preload("res://assets/sprites/monsters/goblin/Take Hit.png"), 4, 12.0, false],
		"death": [preload("res://assets/sprites/monsters/goblin/Death.png"), 4, 10.0, false],
	},
	"mushroom": {
		"name": "Nấm Độc",
		"flying": false,
		"idle": [preload("res://assets/sprites/monsters/mushroom/Idle.png"), 4, 8.0, true],
		"walk": [preload("res://assets/sprites/monsters/mushroom/Run.png"), 8, 9.0, true],
		"chase": [preload("res://assets/sprites/monsters/mushroom/Run.png"), 8, 13.0, true],
		"attack": [preload("res://assets/sprites/monsters/mushroom/Attack.png"), 8, 15.0, false],
		"hurt": [preload("res://assets/sprites/monsters/mushroom/Take Hit.png"), 4, 12.0, false],
		"death": [preload("res://assets/sprites/monsters/mushroom/Death.png"), 4, 10.0, false],
	},
	"skeleton": {
		"name": "Bộ Xương",
		"flying": false,
		"idle": [preload("res://assets/sprites/monsters/skeleton/Idle.png"), 4, 8.0, true],
		"walk": [preload("res://assets/sprites/monsters/skeleton/Walk.png"), 4, 8.0, true],
		"chase": [preload("res://assets/sprites/monsters/skeleton/Walk.png"), 4, 12.0, true],
		"attack": [preload("res://assets/sprites/monsters/skeleton/Attack.png"), 8, 15.0, false],
		"hurt": [preload("res://assets/sprites/monsters/skeleton/Take Hit.png"), 4, 12.0, false],
		"death": [preload("res://assets/sprites/monsters/skeleton/Death.png"), 4, 10.0, false],
	},
	"flying_eye": {
		"name": "Mắt Bay",
		"flying": true,
		"idle": [preload("res://assets/sprites/monsters/flying_eye/Flight.png"), 8, 11.0, true],
		"walk": [preload("res://assets/sprites/monsters/flying_eye/Flight.png"), 8, 12.0, true],
		"chase": [preload("res://assets/sprites/monsters/flying_eye/Flight.png"), 8, 15.0, true],
		"attack": [preload("res://assets/sprites/monsters/flying_eye/Attack.png"), 8, 16.0, false],
		"hurt": [preload("res://assets/sprites/monsters/flying_eye/Take Hit.png"), 4, 12.0, false],
		"death": [preload("res://assets/sprites/monsters/flying_eye/Death.png"), 4, 10.0, false],
	},
}

@export var enemy_kind: String = "goblin"
@export var display_name: String = "Goblin"
@export var move_speed: float = 105.0
@export var max_hp: int = 80
@export var contact_damage: int = 12
@export var detect_range: float = 360.0
@export var attack_range: float = 52.0
@export var exp_reward: int = 35
@export var gold_reward: int = 18
@export var gravity: float = 1150.0

var hp: int
var target: CharacterBody2D = null
var attack_cooldown: float = 0.0
var wander_dir_x: float = 1.0
var wander_timer: float = 0.0
var knockback_timer: float = 0.0
var is_dead: bool = false
var is_attacking: bool = false
var is_hurting: bool = false
var is_chasing: bool = false
var is_aggro: bool = false
var is_flying_enemy: bool = false
var is_dummy: bool = false
var base_sprite_scale: float = 1.85
var home_y: float = 595.0

@onready var anim_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var hp_bar: ProgressBar = $HPBar


func _ready() -> void:
	hp = max_hp
	home_y = global_position.y
	hp_bar.max_value = max_hp
	hp_bar.value = hp
	_style_hp_bar()
	_build_animations()
	anim_sprite.animation_finished.connect(_on_animation_finished)
	anim_sprite.play("idle")
	_pick_new_wander()


func _build_animations() -> void:
	var frames := SpriteFrames.new()
	if enemy_kind == "dummy":
		display_name = "Bù Nhìn"
		is_flying_enemy = false
		is_dummy = true
		base_sprite_scale = 2.4
		anim_sprite.scale = Vector2(base_sprite_scale, base_sprite_scale)
		anim_sprite.offset = Vector2.ZERO
		anim_sprite.position = Vector2(0.0, -14.0)
		hp_bar.position = Vector2(-28.0, -64.0)
		_add_grid_row_anim(frames, "idle", DUMMY_TEX, 0, 4, 32.0, 32.0, 6.0, true)
		_add_grid_row_anim(frames, "hurt", DUMMY_TEX, 1, 5, 32.0, 32.0, 14.0, false)
		_add_grid_row_anim(frames, "death", DUMMY_TEX, 2, 8, 32.0, 32.0, 12.0, false)
	elif enemy_kind == "ghosty" or not MONSTER_SHEETS.has(enemy_kind):
		display_name = "Bóng Ma"
		is_flying_enemy = false
		base_sprite_scale = 2.6
		anim_sprite.scale = Vector2(base_sprite_scale, base_sprite_scale)
		anim_sprite.offset = Vector2(27.0, 0.0)
		anim_sprite.position = Vector2(0.0, -16.0)
		hp_bar.position = Vector2(-28.0, -70.0)
		for anim_name in GHOSTY_TEX:
			var cfg: Array = GHOSTY_TEX[anim_name]
			_add_sheet_anim(frames, anim_name, cfg[0], int(cfg[1]), float(cfg[2]), bool(cfg[3]))
	else:
		var m: Dictionary = MONSTER_SHEETS[enemy_kind]
		display_name = str(m["name"])
		is_flying_enemy = bool(m["flying"])
		base_sprite_scale = 1.85
		anim_sprite.scale = Vector2(base_sprite_scale, base_sprite_scale)
		anim_sprite.offset = Vector2.ZERO
		anim_sprite.position = Vector2(0.0, -16.0)
		hp_bar.position = Vector2(-28.0, -64.0)
		for anim_name in ["idle", "walk", "chase", "attack", "hurt", "death"]:
			var cfg: Array = m[anim_name]
			_add_sheet_anim(frames, anim_name, cfg[0], int(cfg[1]), float(cfg[2]), bool(cfg[3]))

	anim_sprite.sprite_frames = frames


func _add_sheet_anim(
	frames: SpriteFrames,
	anim_name: String,
	tex: Texture2D,
	frame_count: int,
	fps: float,
	loop: bool
) -> void:
	frames.add_animation(anim_name)
	frames.set_animation_speed(anim_name, fps)
	frames.set_animation_loop(anim_name, loop)
	var cell_w: float = float(tex.get_width()) / float(frame_count)
	var cell_h: float = float(tex.get_height())
	for i in range(frame_count):
		var atlas := AtlasTexture.new()
		atlas.atlas = tex
		atlas.region = Rect2(float(i) * cell_w, 0.0, cell_w, cell_h)
		frames.add_frame(anim_name, atlas)


func _on_animation_finished() -> void:
	if anim_sprite.animation == "attack":
		is_attacking = false
	elif anim_sprite.animation == "hurt":
		is_hurting = false
	elif anim_sprite.animation == "death":
		queue_free()


func _style_hp_bar() -> void:
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.12, 0.08, 0.1, 0.85)
	bg.set_corner_radius_all(3)
	hp_bar.add_theme_stylebox_override("background", bg)

	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.95, 0.25, 0.25)
	fill.set_corner_radius_all(3)
	hp_bar.add_theme_stylebox_override("fill", fill)


func _set_facing(dir_x: float) -> void:
	if absf(dir_x) > 0.1:
		anim_sprite.scale.x = -base_sprite_scale if dir_x < 0.0 else base_sprite_scale


func _physics_process(delta: float) -> void:
	if is_dead:
		return

	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	knockback_timer = maxf(0.0, knockback_timer - delta)
	is_chasing = false

	if not is_flying_enemy and not is_on_floor():
		velocity.y += gravity * delta

	if is_dummy:
		velocity.x = 0.0
		move_and_slide()
		_update_animation()
		return

	if knockback_timer > 0.0:
		velocity.x = move_toward(velocity.x, 0.0, 600.0 * delta)
	elif is_aggro and target != null and is_instance_valid(target) and not target.is_dead:
		var dist := global_position.distance_to(target.global_position)
		var dx := target.global_position.x - global_position.x
		var dy := target.global_position.y - global_position.y
		_set_facing(dx)
		if dist <= attack_range:
			velocity.x = 0.0
			if is_flying_enemy:
				velocity.y = 0.0
			if attack_cooldown <= 0.0:
				attack_cooldown = 1.1
				is_attacking = true
				anim_sprite.play("attack")
				target.take_damage(contact_damage)
		elif dist <= detect_range and (absf(dx) > 8.0 or is_flying_enemy):
			is_chasing = true
			velocity.x = signf(dx) * move_speed
			if is_flying_enemy:
				velocity.y = clampf(dy * 2.0, -move_speed, move_speed)
		else:
			_process_wander(delta)
	else:
		_process_wander(delta)

	move_and_slide()
	global_position.x = clampf(global_position.x, 420.0, 2140.0)
	_update_animation()


func _update_animation() -> void:
	if is_dead or is_attacking or is_hurting:
		return
	if absf(velocity.x) > 5.0:
		_set_facing(velocity.x)
		var target_anim := "chase" if is_chasing else "walk"
		if anim_sprite.animation != target_anim:
			anim_sprite.play(target_anim)
	else:
		if anim_sprite.animation != "idle":
			anim_sprite.play("idle")


func _process_wander(delta: float) -> void:
	wander_timer -= delta
	if wander_timer <= 0.0:
		_pick_new_wander()
	velocity.x = wander_dir_x * (move_speed * 0.45)
	if is_flying_enemy:
		var bob_y: float = home_y + sin(Time.get_ticks_msec() * 0.004) * 28.0
		velocity.y = (bob_y - global_position.y) * 2.5


func _pick_new_wander() -> void:
	wander_timer = randf_range(1.2, 2.6)
	var r := randf()
	if r < 0.3:
		wander_dir_x = 0.0
	elif r < 0.65:
		wander_dir_x = -1.0
	else:
		wander_dir_x = 1.0


func take_damage(amount: int, knockback: Vector2 = Vector2.ZERO) -> void:
	if is_dead or hp <= 0:
		return

	var final_dmg: int = clampi(amount, 1, 10) if is_dummy else amount
	is_aggro = not is_dummy
	hp = maxi(0, hp - final_dmg)
	hp_bar.value = hp
	if is_dummy:
		velocity = Vector2.ZERO
		knockback_timer = 0.0
	else:
		velocity = knockback
		knockback_timer = 0.22
	spawn_floating_text.emit(global_position + Vector2(0, -34), "-%d" % final_dmg, Color(1.0, 0.95, 0.4))

	var tween := create_tween()
	anim_sprite.modulate = Color(1.0, 0.45, 0.45)
	tween.tween_property(anim_sprite, "modulate", Color.WHITE, 0.16)

	if hp <= 0:
		is_dead = true
		is_attacking = false
		is_hurting = false
		hp_bar.visible = false
		collision_shape.set_deferred("disabled", true)
		anim_sprite.play("death")
		defeated.emit(exp_reward, gold_reward, global_position)
	elif not is_attacking:
		is_hurting = true
		anim_sprite.play("hurt")


func _add_grid_row_anim(frames: SpriteFrames, anim_name: String, tex: Texture2D, row: int, count: int, cw: float, ch: float, fps: float, loop: bool) -> void:
	frames.add_animation(anim_name)
	frames.set_animation_speed(anim_name, fps)
	frames.set_animation_loop(anim_name, loop)
	for c in range(count):
		var atlas := AtlasTexture.new()
		atlas.atlas = tex
		atlas.region = Rect2(float(c) * cw, float(row) * ch, cw, ch)
		frames.add_frame(anim_name, atlas)
