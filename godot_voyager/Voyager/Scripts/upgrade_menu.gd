extends CanvasLayer

signal upgrade_chosen(upgrade_id: String)

var panel: PanelContainer
var title_label: Label
var buttons: Array[Button] = []

const CHOICES := [
	{"id": "damage", "title": "Reinforced Lasers", "description": "+0.5 projectile damage"},
	{"id": "rate", "title": "Rapid Fire", "description": "Fire 18% faster"},
	{"id": "multi", "title": "Twin Cannons", "description": "+1 projectile per volley"}
]

func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	hide()

func _build_ui() -> void:
	var backdrop := ColorRect.new()
	backdrop.color = Color(0.0, 0.0, 0.0, 0.72)
	backdrop.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(backdrop)

	panel = PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.position = Vector2(-210, -155)
	panel.size = Vector2(420, 310)
	add_child(panel)

	var layout := VBoxContainer.new()
	layout.add_theme_constant_override("separation", 14)
	panel.add_child(layout)

	title_label = Label.new()
	title_label.text = "LEVEL UP — CHOOSE AN UPGRADE"
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	layout.add_child(title_label)

	for choice in CHOICES:
		var button := Button.new()
		button.custom_minimum_size = Vector2(380, 62)
		button.text = "%s\n%s" % [choice.title, choice.description]
		button.pressed.connect(_on_choice_pressed.bind(choice.id))
		layout.add_child(button)
		buttons.append(button)

func show_choices() -> void:
	show()

func _on_choice_pressed(upgrade_id: String) -> void:
	hide()
	upgrade_chosen.emit(upgrade_id)
