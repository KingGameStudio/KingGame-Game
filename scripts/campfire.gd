extends Area2D

signal eat_requested

var can_eat: bool = true
var player_in_range: bool = false

@onready var prompt_label: Label = $PromptLabel
@onready var flame_rect: ColorRect = $FlameRect


func _ready() -> void:
	body_entered.connect(func(b: Node2D) -> void:
		if b.is_in_group("player"):
			player_in_range = true
			prompt_label.visible = true
	)
	body_exited.connect(func(b: Node2D) -> void:
		if b.is_in_group("player"):
			player_in_range = false
			prompt_label.visible = false
	)
	_start_flame_tween()


func reset_for_visit() -> void:
	can_eat = true
	prompt_label.text = "[E] An Ga Nuong"


func _start_flame_tween() -> void:
	if not is_instance_valid(flame_rect):
		return
	var tw: Tween = create_tween().set_loops()
	tw.tween_property(flame_rect, "color", Color(1.0, 0.45, 0.1, 0.9), 0.4)
	tw.tween_property(flame_rect, "color", Color(1.0, 0.72, 0.05, 0.75), 0.4)


func _unhandled_input(event: InputEvent) -> void:
	if player_in_range and event.is_action_pressed("interact"):
		eat_requested.emit()