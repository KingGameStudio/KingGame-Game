extends Area2D

signal portal_activated(target_map: String, spawn_x: float)

@export var target_map: String = "map_2"
@export var spawn_x: float = 150.0
@export var prompt_text: String = "Sang Hang Bóng Tối"

var player_in_range: bool = false
var triggered: bool = false
var pulse_t: float = 0.0

@onready var outer_glow: Polygon2D = $OuterGlow
@onready var label: Label = $Label


func _ready() -> void:
	add_to_group("portals")
	label.text = prompt_text.replace("[E] ", "")
	label.visible = true
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)


func _process(delta: float) -> void:
	pulse_t += delta * 3.0
	var s := 1.0 + sin(pulse_t) * 0.08
	outer_glow.scale = Vector2(s, s)


func _unhandled_input(event: InputEvent) -> void:
	if player_in_range and event.is_action_pressed("interact"):
		portal_activated.emit(target_map, spawn_x)


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player") and not triggered:
		triggered = true
		player_in_range = true
		portal_activated.emit.call_deferred(target_map, spawn_x)


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("player"):
		player_in_range = false
