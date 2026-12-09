extends Area2D

signal home_interact(role: String, obj: Area2D)

@export var home_role: String = "chest"
@export var title_text: String = "Rương Đồ"

var player_in_range: bool = false

@onready var title_label: Label = $TitleLabel
@onready var prompt_label: Label = $PromptLabel


func _ready() -> void:
	add_to_group("home_objects")
	if title_label != null:
		title_label.text = title_text
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _unhandled_input(event: InputEvent) -> void:
	if player_in_range and event.is_action_pressed("interact"):
		home_interact.emit(home_role, self)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = true
		if prompt_label != null:
			prompt_label.visible = true


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = false
		if prompt_label != null:
			prompt_label.visible = false
