extends Area2D

signal interact_requested(npc: Area2D)

@export var npc_name: String = "Trưởng Lão"
@export var npc_role: String = "elder"
@export var texture_path: String = ""
@export var npc_scale: float = 0.0

var player_in_range: bool = false
var idle_t: float = 0.0
var base_sprite_y: float = -16.0
var base_sprite_scale: Vector2 = Vector2(0.85, 0.85)

@onready var sprite: Sprite2D = $Sprite2D
@onready var name_label: Label = $NameLabel
@onready var quest_mark: Label = $QuestMark
@onready var prompt_label: Label = $PromptLabel


func _ready() -> void:
	name_label.text = npc_name
	if texture_path != "" and ResourceLoader.exists(texture_path):
		sprite.texture = load(texture_path)
	if sprite != null:
		var s: float = npc_scale
		if s <= 0.0:
			s = 0.82 if npc_role == "merchant" else (0.96 if npc_role in ["blacksmith", "guild"] else 0.88)
		sprite.scale = Vector2(s, s)
		sprite.position.y = -18.0 * (s / 0.85)
		base_sprite_y = sprite.position.y
		base_sprite_scale = sprite.scale
	if npc_role != "elder":
		quest_mark.visible = false
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _process(delta: float) -> void:
	idle_t += delta * 2.8
	if sprite != null:
		sprite.position.y = base_sprite_y + sin(idle_t) * 2.2
		sprite.scale = Vector2(base_sprite_scale.x * (1.0 + cos(idle_t) * 0.02), base_sprite_scale.y * (1.0 - cos(idle_t) * 0.03))


func _unhandled_input(event: InputEvent) -> void:
	if player_in_range and event.is_action_pressed("interact"):
		interact_requested.emit(self)


func set_quest_state(mark_text: String) -> void:
	quest_mark.text = mark_text
	quest_mark.visible = mark_text != ""


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = true
		prompt_label.visible = true


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = false
		prompt_label.visible = false
