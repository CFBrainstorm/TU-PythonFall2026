extends CharacterBody2D

signal experience_collected(amount: int)
signal player_destroyed
signal health_changed(current_health: int)


@export var move_speed: float = 420.0
@export var fire_interval: float = 0.38
@export var projectile_damage: float = 1.0
@export var projectile_count: int = 1
@export var projectile_scene: PackedScene

var health: int = 5
var _fire_timer: float = 0.0

var invulnerable: bool = false
var invulnerability_duration: float = 0.8
var invulnerability_timer: float = 0.0

func _ready() -> void:
	add_to_group("player")
	$PickupArea.area_entered.connect(_on_pickup_area_entered)

func _physics_process(delta: float) -> void:
	if invulnerable:
		invulnerability_timer -= delta

	if invulnerability_timer <= 0.0:
		invulnerable = false

	var direction := Input.get_axis("ui_left", "ui_right")
	velocity = Vector2(direction * move_speed, 0.0)
	move_and_slide()

	global_position.x = clampf(global_position.x, 24.0, 936.0)
	_fire_timer -= delta

	if _fire_timer <= 0.0:
		_fire()
		_fire_timer = fire_interval

func _fire() -> void:
	if projectile_scene == null:
		return

	var count := maxi(1, projectile_count)
	for i in range(count):
		var shot := projectile_scene.instantiate()
		get_tree().current_scene.add_child(shot)
		var spread := (float(i) - float(count - 1) / 2.0) * 18.0
		shot.global_position = global_position + Vector2(spread, -24.0)
		shot.damage = projectile_damage

func take_damage(amount: int = 1) -> void:
	if invulnerable:
		return

	health -= amount
	health_changed.emit(health)

	if health <= 0:
		player_destroyed.emit()
		queue_free()
		return

	invulnerable = true
	invulnerability_timer = invulnerability_duration

func _on_pickup_area_entered(area: Area2D) -> void:
	if area.has_method("collect"):
		experience_collected.emit(area.xp_value)
		area.collect()

func _draw() -> void:
	var points := PackedVector2Array([
		Vector2(0, -20), Vector2(17, 14), Vector2(0, 8), Vector2(-17, 14)
	])
	draw_colored_polygon(points, Color(0.25, 0.8, 1.0))
	draw_circle(Vector2.ZERO, 4.0, Color(0.9, 0.98, 1.0))
