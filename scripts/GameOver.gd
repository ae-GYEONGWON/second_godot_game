extends CanvasLayer

# ============================================================
# GameOver.gd — 게임오버 / 승리 결과 화면
# ============================================================

var title_label: Label
var stats_label: Label
var restart_btn: Button


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()


func _build_ui() -> void:
	var bg = ColorRect.new()
	bg.color = Color(0, 0, 0, 0.75)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	var panel = Panel.new()
	panel.custom_minimum_size = Vector2(450, 280)
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.position = Vector2(-225, -140)
	add_child(panel)

	var vbox = VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 20)
	panel.add_child(vbox)

	title_label = Label.new()
	title_label.text = "GAME OVER"
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", 36)
	vbox.add_child(title_label)

	stats_label = Label.new()
	stats_label.text = ""
	stats_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	stats_label.add_theme_font_size_override("font_size", 18)
	vbox.add_child(stats_label)

	restart_btn = Button.new()
	restart_btn.text = "RESTART"
	restart_btn.custom_minimum_size = Vector2(200, 50)
	restart_btn.pressed.connect(_on_restart_pressed)
	vbox.add_child(restart_btn)


func show_result(won: bool, time: float, level: int) -> void:
	visible = true
	if won:
		title_label.text = "YOU SURVIVED!"
		title_label.add_theme_color_override("font_color", Color(0.2, 1.0, 0.3))
	else:
		title_label.text = "GAME OVER"
		title_label.add_theme_color_override("font_color", Color(1.0, 0.2, 0.2))

	stats_label.text = "Survived: %.1fs\nLevel Reached: %d" % [time, level]


func _on_restart_pressed() -> void:
	GameManager.restart()
