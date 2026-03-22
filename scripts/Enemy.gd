extends CharacterBody2D

# ============================================================
# Enemy.gd — 적 캐릭터
# 플레이어 추적, 접촉 데미지, 처치 시 XP 드롭
# ============================================================

signal died(xp_value: int, pos: Vector2)

@export var max_health: int = 30
@export var speed: float = 80.0
@export var damage: int = 10
@export var xp_value: int = 5

var current_health: int
var player: Node2D = null
var xp_gem_scene: PackedScene
var xp_gems_container: Node2D = null

# 데미지 쿨다운 (초당 1회로 제한)
var damage_cooldown: float = 0.0
const DAMAGE_INTERVAL: float = 1.0


func _ready() -> void:
	add_to_group("enemies")
	current_health = max_health
	xp_gem_scene = load("res://scenes/XPGem.tscn")

	var players = get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		player = players[0]


func _physics_process(delta: float) -> void:
	if GameManager.is_game_over:
		return
	if player == null:
		return

	# 플레이어 방향으로 이동
	var dir = (player.global_position - global_position).normalized()
	velocity = dir * speed
	move_and_slide()

	# 충돌 감지 (move_and_slide 결과 활용)
	if damage_cooldown > 0.0:
		damage_cooldown -= delta

	for i in get_slide_collision_count():
		var collision = get_slide_collision(i)
		var collider = collision.get_collider()
		if collider and collider.is_in_group("player"):
			if damage_cooldown <= 0.0:
				collider.take_damage(damage)
				damage_cooldown = DAMAGE_INTERVAL


func take_damage(amount: int) -> void:
	current_health -= amount
	if current_health <= 0:
		_die()


func _die() -> void:
	emit_signal("died", xp_value, global_position)
	_drop_xp_gem()
	queue_free()


func _drop_xp_gem() -> void:
	if xp_gem_scene == null:
		return
	var gem = xp_gem_scene.instantiate()
	gem.global_position = global_position
	gem.setup(xp_value)

	# xp_gems_container가 있으면 거기에, 없으면 씬 루트에
	if xp_gems_container:
		xp_gems_container.add_child(gem)
	else:
		get_tree().current_scene.add_child(gem)


func setup(hp: int, spd: float, dmg: int, xp: int) -> void:
	max_health = hp
	current_health = hp
	speed = spd
	damage = dmg
	xp_value = xp
