extends Area2D

@export var speed: float = 520.0
var direction: Vector2 = Vector2.RIGHT
var damage: int = 38
var life_time: float = 1.6


func _ready() -> void:
	body_entered.connect(_on_body_entered)


func setup(dir: Vector2, dmg: int) -> void:
	direction = dir.normalized()
	damage = dmg
	rotation = direction.angle()


func _process(delta: float) -> void:
	global_position += direction * speed * delta
	life_time -= delta
	if life_time <= 0.0:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body.has_method("take_damage"):
		body.take_damage(damage, direction * 260.0)
		queue_free()
