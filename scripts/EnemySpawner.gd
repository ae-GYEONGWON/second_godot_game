extends Node2D

# ============================================================
# EnemySpawner.gd — 시간 기반 웨이브 스폰
# ============================================================

var enemy_scene: PackedScene
var spawn_radius: float = 450.0
var player: Node2D = null
var enemies_container: Node2D = null
var xp_gems_container: Node2D = null

var spawn_timer: Timer
var current_wave: int = 0

# 웨이브 설정: [interval, count, hp, speed, damage, xp]
const WAVE_CONFIG = [
	{"interval": 3.0, "count": 1, "hp": 30,  "speed": 80.0,  "damage": 10, "xp": 5},
	{"interval": 2.0, "count": 2, "hp": 50,  "speed": 100.0, "damage": 15, "xp": 8},
	{"interval": 1.0, "count": 3, "hp": 80,  "speed": 120.0, "damage": 20, "xp": 12},
]


func _ready() -> void:
	enemy_scene = load("res://scenes/Enemy.tscn")
	spawn_timer = Timer.new()
	spawn_timer.wait_time = WAVE_CONFIG[0]["interval"]
	spawn_timer.autostart = true
	spawn_timer.timeout.connect(_on_spawn_timer_timeout)
	add_child(spawn_timer)


func setup(p: Node2D, e_container: Node2D) -> void:
	player = p
	enemies_container = e_container
	# XPGems 컨테이너는 Main 씬에서 찾기
	xp_gems_container = e_container.get_parent().get_node_or_null("XPGems")


func _process(_delta: float) -> void:
	if GameManager.is_game_over:
		spawn_timer.stop()
		return

	var t = GameManager.game_time
	var new_wave = 0
	if t >= 20.0:
		new_wave = 2
	elif t >= 10.0:
		new_wave = 1
	else:
		new_wave = 0

	if new_wave != current_wave:
		current_wave = new_wave
		spawn_timer.wait_time = WAVE_CONFIG[current_wave]["interval"]
		spawn_timer.start()


func _on_spawn_timer_timeout() -> void:
	if GameManager.is_game_over:
		return
	if player == null:
		return

	var cfg = WAVE_CONFIG[current_wave]
	for i in cfg["count"]:
		_spawn_enemy(cfg)


func _spawn_enemy(cfg: Dictionary) -> void:
	if enemy_scene == null:
		return

	var angle = randf() * TAU
	var spawn_pos = Vector2.ZERO
	if player:
		spawn_pos = player.global_position + Vector2(cos(angle), sin(angle)) * spawn_radius
	else:
		spawn_pos = Vector2(cos(angle), sin(angle)) * spawn_radius

	var enemy = enemy_scene.instantiate()
	enemy.global_position = spawn_pos
	enemy.setup(cfg["hp"], cfg["speed"], cfg["damage"], cfg["xp"])
	enemy.xp_gems_container = xp_gems_container

	if enemies_container:
		enemies_container.add_child(enemy)
	else:
		get_tree().current_scene.add_child(enemy)
