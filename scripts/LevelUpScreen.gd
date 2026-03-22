extends CanvasLayer

# ============================================================
# LevelUpScreen.gd — 레벨업 카드 선택 UI
# ============================================================

signal option_selected(option_type: String)

var panel: Panel
var title_label: Label
var btn_damage: Button
var btn_speed: Button
var btn_hp: Button


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()


func _build_ui() -> void:
	# 배경 반투명 패널
	var bg = ColorRect.new()
	bg.color = Color(0, 0, 0, 0.6)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	panel = Panel.new()
	panel.custom_minimum_size = Vector2(400, 300)
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.position = Vector2(-200, -150)
	add_child(panel)

	var vbox = VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 16)
	panel.add_child(vbox)

	title_label = Label.new()
	title_label.text = "LEVEL UP! Choose an upgrade:"
	title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_label.add_theme_font_size_override("font_size", 20)
	vbox.add_child(title_label)

	btn_damage = Button.new()
	btn_damage.text = "DAMAGE UP (+10 damage)"
	btn_damage.custom_minimum_size = Vector2(300, 50)
	btn_damage.pressed.connect(func(): _on_option_pressed("damage_up"))
	vbox.add_child(btn_damage)

	btn_speed = Button.new()
	btn_speed.text = "SPEED UP (+30 move speed)"
	btn_speed.custom_minimum_size = Vector2(300, 50)
	btn_speed.pressed.connect(func(): _on_option_pressed("speed_up"))
	vbox.add_child(btn_speed)

	btn_hp = Button.new()
	btn_hp.text = "HEAL (+30 HP)"
	btn_hp.custom_minimum_size = Vector2(300, 50)
	btn_hp.pressed.connect(func(): _on_option_pressed("hp_restore"))
	vbox.add_child(btn_hp)


func show_options() -> void:
	visible = true
	GameManager.set_paused(true)


func _on_option_pressed(type: String) -> void:
	emit_signal("option_selected", type)
	visible = false
