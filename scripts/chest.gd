extends Area2D

signal open_requested(chest: Area2D)

var storage: Array[Dictionary] = []
const MAX_CAPACITY: int = 30
var player_in_range: bool = false

@onready var prompt_label: Label = $PromptLabel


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


func _unhandled_input(event: InputEvent) -> void:
	if player_in_range and event.is_action_pressed("interact"):
		open_requested.emit(self)


func get_item_count() -> int:
	return storage.size()


func add_item(item_id: String, qty: int) -> bool:
	if storage.size() >= MAX_CAPACITY:
		return false
	for slot in storage:
		if slot["id"] == item_id:
			slot["qty"] += qty
			return true
	storage.append({"id": item_id, "qty": qty})
	return true


func remove_item(index: int) -> Dictionary:
	if index < 0 or index >= storage.size():
		return {}
	var item: Dictionary = storage[index].duplicate()
	storage.remove_at(index)
	return item