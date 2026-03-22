extends Node2D

# ============================================================
# Weapon.gd — 자동 공격 무기
# 가장 가까운 적을 조준하여 투사체 발사
# ============================================================

@export var damage: int = 20
@export var fire_rate: float = 1.5   # 초당 발사 횟수

var projectile_scene: PackedScene
var projectiles_container: Node2D = null

var fire_timer: float = 0.0
var current_target: Node2D = null


func _ready() -> void:
	projectile_scene = load("res://scenes/Projectile.tscn")
	# fire_timer를 fire_rate 값으로 초기화하여 게임 시작 직후 바로 발사
	fire_timer = 1.0 / fire_rate


func _process(delta: float) -> void:
	if GameManager.is_game_over or GameManager.is_paused:
		return

	fire_timer -= delta
	if fire_timer <= 0.0:
		current_target = _find_nearest_enemy()
		if current_target:
			_fire()
		fire_timer = 1.0 / fire_rate


func _find_nearest_enemy() -> Node2D:
	var enemies = get_tree().get_nodes_in_group("enemies")
	if enemies.is_empty():
		return null

	var nearest: Node2D = null
	var min_dist: float = INF

	for enemy in enemies:
		if not is_instance_valid(enemy):
			continue
		var dist = global_position.distance_to(enemy.global_position)
		if dist < min_dist:
			min_dist = dist
			nearest = enemy

	return nearest


func _fire() -> void:
	if projectile_scene == null or current_target == null:
		return
	if not is_instance_valid(current_target):
		return

	var direction = (current_target.global_position - global_position).normalized()

	var proj = projectile_scene.instantiate()
	proj.global_position = global_position
	proj.setup(direction, damage)

	# 투사체를 컨테이너 또는 씬 루트에 추가
	if projectiles_container and is_instance_valid(projectiles_container):
		projectiles_container.add_child(proj)
	else:
		get_tree().current_scene.add_child(proj)
