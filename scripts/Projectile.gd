extends Area2D

# ============================================================
# Projectile.gd — 투사체
# 방향으로 날아가 적과 충돌 시 데미지 적용
# ============================================================

@export var speed: float = 400.0

var damage: int = 20
var direction: Vector2 = Vector2.RIGHT
var lifetime: float = 3.0
var hit: bool = false


func _ready() -> void:
	add_to_group("projectiles")
	body_entered.connect(_on_body_entered)


func _physics_process(delta: float) -> void:
	if GameManager.is_game_over:
		return

	global_position += direction * speed * delta

	lifetime -= delta
	if lifetime <= 0.0:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if hit:
		return
	if body.is_in_group("enemies"):
		hit = true
		body.take_damage(damage)
		queue_free()


func setup(dir: Vector2, dmg: int) -> void:
	direction = dir.normalized()
	damage = dmg
