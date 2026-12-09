extends CharacterBody2D

signal trade_requested(other: Node2D)
signal spawn_floating_text(pos: Vector2, text: String, color: Color)

const GAME_DATA := preload("res://scripts/game_data.gd")

@export var bot_name: String = "CaDic_99"
@export var char_id: String = "thief"
@export var bot_level: int = 12
@export var bot_power: int = 18500
@export var bot_clan: String = "Trái Đất Pro"
@export var max_hp: int = 180
@export var atk: int = 16
@export var move_speed: float = 150.0
@export var gravity: float = 1150.0

var hp: int = 180
var is_dead: bool = false
var is_aggro: bool = false
var target: CharacterBody2D = null
var wander_dir: float = 1.0
var wander_timer: float = 0.0
var attack_cooldown: float = 0.0
var knockback_timer: float = 0.0

@onready var anim_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var name_label: Label = $NameLabel
@onready var hp_bar: ProgressBar = $HPBar


func _ready() -> void:
	add_to_group("other_players")
	hp = max_hp
	name_label.text = bot_name
	hp_bar.max_value = max_hp
	hp_bar.value = hp
	_style_hp_bar()

	anim_sprite.sprite_frames = GAME_DATA.build_character_frames(char_id)
	anim_sprite.scale = Vector2.ONE * (3.8 * GAME_DATA.get_character_scale(char_id))
	anim_sprite.play("idle")
	wander_timer = randf_range(1.2, 2.8)


func _style_hp_bar() -> void:
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.1, 0.1, 0.14, 0.85)
	hp_bar.add_theme_stylebox_override("background", bg)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.25, 0.85, 0.45)
	hp_bar.add_theme_stylebox_override("fill", fill)


func _physics_process(delta: float) -> void:
	if is_dead:
		return

	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	knockback_timer = maxf(0.0, knockback_timer - delta)

	if not is_on_floor():
		velocity.y += gravity * delta

	if knockback_timer > 0.0:
		velocity.x = move_toward(velocity.x, 0.0, 600.0 * delta)
	elif is_aggro and target != null and is_instance_valid(target) and not target.is_dead:
		if not target.pk_enabled:
			is_aggro = false
		else:
			var dx: float = target.global_position.x - global_position.x
			var dy: float = absf(target.global_position.y - global_position.y)
			if absf(dx) > 48.0:
				var dir: float = signf(dx)
				velocity.x = dir * move_speed
				anim_sprite.flip_h = (dir < 0.0)
				if anim_sprite.animation != "run":
					anim_sprite.play("run")
			else:
				velocity.x = 0.0
				if dy <= 68.0 and attack_cooldown <= 0.0:
					attack_cooldown = 0.9
					anim_sprite.play("attack")
					target.take_damage(atk)
	else:
		wander_timer -= delta
		if wander_timer <= 0.0:
			wander_timer = randf_range(1.5, 3.2)
			wander_dir = [-1.0, 0.0, 1.0].pick_random()
			if randf() < 0.25 and is_on_floor():
				velocity.y = -390.0
		velocity.x = wander_dir * (move_speed * 0.65)
		if absf(velocity.x) > 5.0:
			anim_sprite.flip_h = (velocity.x < 0.0)
			if anim_sprite.animation != "run":
				anim_sprite.play("run")
		else:
			if anim_sprite.animation != "idle":
				anim_sprite.play("idle")

	move_and_slide()
	global_position.x = clampf(global_position.x, 80.0, 2120.0)


func take_damage(amount: int, knockback: Vector2 = Vector2.ZERO) -> void:
	if is_dead:
		return
	hp = maxi(0, hp - amount)
	hp_bar.value = hp
	is_aggro = true
	knockback_timer = 0.16
	velocity = knockback
	spawn_floating_text.emit(global_position + Vector2(0, -36), "-%d" % amount, Color(1.0, 0.45, 0.35))

	if hp <= 0:
		is_dead = true
		is_aggro = false
		anim_sprite.play("death")
		if target != null and is_instance_valid(target):
			target.add_gold(35)
			target.gain_power(60, 80)
			spawn_floating_text.emit(global_position + Vector2(0, -56), "+35 Vàng | +80 Tiềm năng!", Color(1.0, 0.9, 0.3))
		await get_tree().create_timer(3.0).timeout
		if is_instance_valid(self):
			hp = max_hp
			hp_bar.value = hp
			is_dead = false
			anim_sprite.play("idle")
