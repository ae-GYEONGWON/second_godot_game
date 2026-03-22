extends CharacterBody2D

# ============================================================
# Player.gd — 플레이어 캐릭터
# WASD 이동, HP 관리, 무기 마운트
# ============================================================

signal health_changed(current: int, max_hp: int)
signal died

@export var max_health: int = 100
@export var speed: float = 200.0

var current_health: int
var is_dead: bool = false

@onready var weapon_mount: Node2D = $WeaponMount
@onready var health_bar: ProgressBar = $HealthBar


func _ready() -> void:
	add_to_group("player")
	current_health = max_health
	_update_health_bar()


func _physics_process(delta: float) -> void:
	if is_dead or GameManager.is_game_over:
		return

	var input_dir = Vector2.ZERO
	if Input.is_action_pressed("ui_right") or Input.is_key_pressed(KEY_D):
		input_dir.x += 1
	if Input.is_action_pressed("ui_left") or Input.is_key_pressed(KEY_A):
		input_dir.x -= 1
	if Input.is_action_pressed("ui_down") or Input.is_key_pressed(KEY_S):
		input_dir.y += 1
	if Input.is_action_pressed("ui_up") or Input.is_key_pressed(KEY_W):
		input_dir.y -= 1

	if input_dir.length() > 0:
		input_dir = input_dir.normalized()

	velocity = input_dir * speed
	move_and_slide()

	# 화면 경계 클램프
	var vp = get_viewport_rect()
	global_position.x = clamp(global_position.x, 0, vp.size.x)
	global_position.y = clamp(global_position.y, 0, vp.size.y)


func take_damage(amount: int) -> void:
	if is_dead:
		return
	current_health -= amount
	current_health = max(current_health, 0)
	emit_signal("health_changed", current_health, max_health)
	_update_health_bar()
	if current_health <= 0:
		_die()


func heal(amount: int) -> void:
	current_health += amount
	current_health = min(current_health, max_health)
	emit_signal("health_changed", current_health, max_health)
	_update_health_bar()


func _die() -> void:
	if is_dead:
		return
	is_dead = true
	emit_signal("died")
	GameManager.end_game(false)


func _update_health_bar() -> void:
	if health_bar:
		health_bar.max_value = max_health
		health_bar.value = current_health
