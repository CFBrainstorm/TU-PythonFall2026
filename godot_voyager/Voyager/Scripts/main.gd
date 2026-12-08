extends Node2D

const ENEMY_SCENE: PackedScene = preload("res://Scenes/Enemy.tscn")

@onready var player: CharacterBody2D = $Player
@onready var spawn_timer: Timer = $SpawnTimer
@onready var status_label: Label = $HUD/Status
@onready var upgrade_menu: CanvasLayer = $UpgradeMenu

var level: int = 1
var current_xp: int = 0
var xp_to_next_level: int = 15
var enemies_defeated: int = 0
var game_over_overlay: Control

func _ready() -> void:
	player.experience_collected.connect(_on_experience_collected)
	player.player_destroyed.connect(_on_player_destroyed)
	player.health_changed.connect(_on_player_health_changed)

	spawn_timer.timeout.connect(_spawn_enemy)
	upgrade_menu.upgrade_chosen.connect(_on_upgrade_chosen)

	_create_game_over_screen()
	_update_hud()

func _spawn_enemy() -> void:
	var enemy := ENEMY_SCENE.instantiate()
	add_child(enemy)
	enemy.global_position = Vector2(randf_range(35.0, 925.0), -25.0)
	# Slightly increase pressure as the run continues.
	enemy.speed = randf_range(85.0, 135.0) + float(level - 1) * 3.0

func _on_experience_collected(amount: int) -> void:
	current_xp += amount
	if current_xp >= xp_to_next_level:
		current_xp -= xp_to_next_level
		level += 1
		xp_to_next_level = int(15 + level * 7)
		_show_upgrade_choices()
	_update_hud()

func _show_upgrade_choices() -> void:
	get_tree().paused = true
	upgrade_menu.show_choices()

func _on_upgrade_chosen(upgrade_id: String) -> void:
	match upgrade_id:
		"damage":
			player.projectile_damage += 0.5
		"rate":
			player.fire_interval = maxf(0.12, player.fire_interval * 0.82)
		"multi":
			player.projectile_count += 1
	get_tree().paused = false
	_update_hud()


func _on_player_health_changed(current_health: int) -> void:
	_update_hud()


func _on_player_destroyed() -> void:
	spawn_timer.stop()
	status_label.text = "Your ship has been destroyed!"

	game_over_overlay.show()
	get_tree().paused = true


func _restart_game() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()


func _quit_game() -> void:
	get_tree().quit()

func _update_hud() -> void:
	if is_instance_valid(player):
		status_label.text = "Level: %d    XP: %d / %d    HP: %d" % [
			level, current_xp, xp_to_next_level, player.health
		]
		

func _create_game_over_screen() -> void:
	game_over_overlay = Control.new()
	game_over_overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	game_over_overlay.position = Vector2.ZERO
	game_over_overlay.size = get_viewport_rect().size
	game_over_overlay.process_mode = Node.PROCESS_MODE_ALWAYS
	game_over_overlay.z_index = 100
	add_child(game_over_overlay)

	var background := ColorRect.new()
	background.color = Color(0.0, 0.0, 0.0, 0.8)
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_STOP
	game_over_overlay.add_child(background)

	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	game_over_overlay.add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(400, 250)
	center.add_child(panel)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 20)
	panel.add_child(layout)

	var title := Label.new()
	title.text = "GAME OVER"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 36)
	layout.add_child(title)

	var restart_button := Button.new()
	restart_button.text = "Restart"
	restart_button.pressed.connect(_restart_game)
	layout.add_child(restart_button)

	var quit_button := Button.new()
	quit_button.text = "Quit"
	quit_button.pressed.connect(_quit_game)
	layout.add_child(quit_button)

	game_over_overlay.hide()

func _draw() -> void:
	# Dark starfield-style background.
	draw_rect(Rect2(0, 0, 960, 540), Color(0.025, 0.035, 0.09))
	for i in range(55):
		var x := float((i * 173) % 960)
		var y := float((i * 97) % 540)
		draw_circle(Vector2(x, y), 1.0, Color(0.55, 0.65, 0.85, 0.65))
