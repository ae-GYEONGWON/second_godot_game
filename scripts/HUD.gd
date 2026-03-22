extends CanvasLayer

# ============================================================
# HUD.gd — 인게임 UI
# HP바, XP바, 타이머, 레벨 표시
# ============================================================

var hp_bar: ProgressBar
var xp_bar: ProgressBar
var timer_label: Label
var level_label: Label

var player_ref: Node = null


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	_build_ui()
	GameManager.level_up.connect(_on_level_up)
	GameManager.xp_gained.connect(_on_xp_gained)


func _build_ui() -> void:
	var container = Control.new()
	container.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(container)

	# --- HP 바 ---
	hp_bar = ProgressBar.new()
	hp_bar.name = "HPBar"
	hp_bar.custom_minimum_size = Vector2(200, 20)
	hp_bar.position = Vector2(10, 10)
	hp_bar.max_value = 100
	hp_bar.value = 100
	hp_bar.show_percentage = false
	container.add_child(hp_bar)

	var hp_label = Label.new()
	hp_label.text = "HP"
	hp_label.position = Vector2(10, -2)
	hp_bar.add_child(hp_label)

	# --- XP 바 ---
	xp_bar = ProgressBar.new()
	xp_bar.name = "XPBar"
	xp_bar.custom_minimum_size = Vector2(200, 20)
	xp_bar.position = Vector2(10, 38)
	xp_bar.max_value = 10
	xp_bar.value = 0
	xp_bar.show_percentage = false
	container.add_child(xp_bar)

	var xp_label_node = Label.new()
	xp_label_node.text = "XP"
	xp_label_node.position = Vector2(10, -2)
	xp_bar.add_child(xp_label_node)

	# --- 레벨 라벨 ---
	level_label = Label.new()
	level_label.name = "LevelLabel"
	level_label.text = "LV. 1"
	level_label.position = Vector2(220, 10)
	level_label.add_theme_font_size_override("font_size", 18)
	container.add_child(level_label)

	# --- 타이머 라벨 (중앙 상단) ---
	timer_label = Label.new()
	timer_label.name = "TimerLabel"
	timer_label.text = "TIME: 0.0"
	timer_label.position = Vector2(580, 10)
	timer_label.add_theme_font_size_override("font_size", 22)
	container.add_child(timer_label)


func setup(player: Node) -> void:
	player_ref = player
	if player_ref and player_ref.has_signal("health_changed"):
		player_ref.health_changed.connect(update_hp)
	update_hp(player_ref.current_health, player_ref.max_health)
	update_xp(GameManager.current_xp, GameManager.xp_to_next_level)
	update_level(GameManager.current_level)


func _process(_delta: float) -> void:
	update_timer(GameManager.game_time)


func update_hp(current: int, max_hp: int) -> void:
	if hp_bar:
		hp_bar.max_value = max_hp
		hp_bar.value = current


func update_xp(current: int, max_xp: int) -> void:
	if xp_bar:
		xp_bar.max_value = max_xp
		xp_bar.value = current


func update_timer(time: float) -> void:
	if timer_label:
		var remaining = max(0.0, 30.0 - time)
		timer_label.text = "TIME: %.1f" % remaining


func update_level(level: int) -> void:
	if level_label:
		level_label.text = "LV. %d" % level


func _on_level_up(new_level: int) -> void:
	update_level(new_level)
	update_xp(GameManager.current_xp, GameManager.xp_to_next_level)


func _on_xp_gained(_amount: int) -> void:
	update_xp(GameManager.current_xp, GameManager.xp_to_next_level)
