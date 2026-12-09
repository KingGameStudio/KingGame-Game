extends Area2D

const GAME_DATA := preload("res://scripts/game_data.gd")

var item_id: String = "hp_potion"
var qty: int = 1
var base_y: float = 0.0
var t: float = 0.0
var collected: bool = false

@onready var visual: Polygon2D = $Visual
@onready var label: Label = $Label


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	base_y = global_position.y
	if GAME_DATA.ITEMS.has(item_id):
		var data: Dictionary = GAME_DATA.ITEMS[item_id]
		visual.color = data["color"]
		label.text = data["name"]


func _process(delta: float) -> void:
	if collected:
		return
	t += delta * 3.5
	global_position.y = base_y + sin(t) * 4.0


func _physics_process(_delta: float) -> void:
	if collected:
		return
	for body in get_overlapping_bodies():
		collect(body)
		if collected:
			return
	for p in get_tree().get_nodes_in_group("player"):
		if p is Node2D and is_instance_valid(p) and global_position.distance_to(p.global_position) <= 52.0:
			collect(p)
			if collected:
				return


func collect(body: Node2D) -> void:
	if collected:
		return
	if body != null and is_instance_valid(body) and body.is_in_group("player") and body.has_method("add_item"):
		collected = true
		body.add_item(item_id, qty)
		if body.has_signal("spawn_floating_text"):
			var name_str: String = GAME_DATA.ITEMS.get(item_id, {}).get("name", "Vật phẩm")
			body.spawn_floating_text.emit(global_position + Vector2(0, -20), "+%d %s" % [qty, name_str], Color(0.55, 1.0, 0.75))
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	collect(body)
