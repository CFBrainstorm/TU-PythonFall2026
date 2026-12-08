extends Area2D

@export var xp_value: int = 5
@export var fall_speed: float = 45.0

func _process(delta: float) -> void:
	global_position.y += fall_speed * delta
	if global_position.y > 590.0:
		queue_free()

func collect() -> void:
	queue_free()

func _draw() -> void:
	draw_circle(Vector2.ZERO, 8.0, Color(0.35, 1.0, 0.55))
	draw_circle(Vector2.ZERO, 3.0, Color(0.85, 1.0, 0.9))
