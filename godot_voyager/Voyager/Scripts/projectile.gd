extends Area2D

@export var speed: float = 620.0
var damage: float = 1.0

func _ready() -> void:
	area_entered.connect(_on_area_entered)

func _process(delta: float) -> void:
	global_position.y -= speed * delta
	if global_position.y < -30.0:
		queue_free()

func _on_area_entered(area: Area2D) -> void:
	if area.has_method("take_damage"):
		area.take_damage(damage)
		queue_free()

func _draw() -> void:
	draw_rect(Rect2(-3, -8, 6, 16), Color(1.0, 0.9, 0.35))
