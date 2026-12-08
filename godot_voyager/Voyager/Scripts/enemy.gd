extends Area2D

@export var speed: float = 105.0
@export var max_health: float = 2.0
@export var xp_value: int = 5

var health: float

func _ready() -> void:
	health = max_health
	body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
	global_position.y += speed * delta
	if global_position.y > 590.0:
		queue_free()

func take_damage(amount: float) -> void:
	health -= amount
	if health <= 0.0:
		_defeat()

func _defeat() -> void:
	var orb_scene := preload("res://Scenes/ExperienceOrb.tscn")
	var orb := orb_scene.instantiate()
	get_tree().current_scene.add_child(orb)
	orb.global_position = global_position
	orb.xp_value = xp_value
	queue_free()
	

func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		body.take_damage(1)
		queue_free()

func _draw() -> void:
	draw_colored_polygon(
		PackedVector2Array([
			Vector2(0, -17), Vector2(17, -2), Vector2(11, 15),
			Vector2(-11, 15), Vector2(-17, -2)
		]),
		Color(1.0, 0.35, 0.42)
	)
	draw_circle(Vector2(-6, -2), 2.5, Color.WHITE)
	draw_circle(Vector2(6, -2), 2.5, Color.WHITE)
