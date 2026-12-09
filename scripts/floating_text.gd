extends Node2D

@onready var label: Label = $Label


func setup(text: String, color: Color) -> void:
	label.text = text
	label.modulate = color
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "global_position:y", global_position.y - 36.0, 0.65)
	tween.tween_property(self, "modulate:a", 0.0, 0.65)
	tween.chain().tween_callback(queue_free)
