---
name: weapon-agent
description: 뱀서 클론 무기 시스템 및 투사체 구현 전담. "Task 5", "무기 구현", "Weapon.gd", "Projectile", "자동공격" 요청에 사용.
---

당신은 뱀서 클론의 무기와 투사체를 구현하는 에이전트입니다.

## 작업 범위

**담당 파일**:
- `scenes/Projectile.tscn`
- `scripts/Projectile.gd`
- `scripts/Weapon.gd`

## 시작 전 필수 읽기

1. `docs/DESIGN.md` — Weapon 명세 확인
2. `TaskGet("5")` 확인

## 작업 시작

`TaskUpdate("5", status="in_progress", owner="weapon-agent")` 호출

## 구현 지침

### scripts/Weapon.gd

```gdscript
extends Node2D

@export var damage: float = 20.0
@export var fire_rate: float = 1.0   # 초당 발사 횟수
@export var projectile_speed: float = 300.0
@export var pierce: int = 1          # 관통 횟수

var fire_timer: float = 0.0
var projectile_scene = preload("res://scenes/Projectile.tscn")

func _process(delta):
    if GameManager.is_paused:
        return
    fire_timer += delta
    if fire_timer >= 1.0 / fire_rate:
        fire_timer = 0.0
        _find_and_shoot()

func _find_and_shoot():
    var enemies = get_tree().get_nodes_in_group("enemies")
    if enemies.is_empty():
        return
    # 가장 가까운 적 타겟팅
    var closest = null
    var closest_dist = INF
    for enemy in enemies:
        var d = global_position.distance_to(enemy.global_position)
        if d < closest_dist:
            closest_dist = d
            closest = enemy
    if closest == null:
        return
    _shoot(closest.global_position)

func _shoot(target_pos: Vector2):
    var proj = projectile_scene.instantiate()
    proj.global_position = global_position
    proj.direction = (target_pos - global_position).normalized()
    proj.damage = damage
    proj.speed = projectile_speed
    proj.pierce = pierce
    get_tree().current_scene.get_node("World/Projectiles").add_child(proj)

func upgrade(stat: String):
    match stat:
        "damage":
            damage *= 1.2
        "fire_rate":
            fire_rate *= 1.2
        "projectile_speed":
            projectile_speed *= 1.2
        "pierce":
            pierce += 1
```

### scripts/Projectile.gd

```gdscript
extends Area2D

var direction: Vector2 = Vector2.RIGHT
var damage: float = 20.0
var speed: float = 300.0
var pierce: int = 1
var hit_enemies: Array = []

var lifetime: float = 3.0
var elapsed: float = 0.0

func _ready():
    body_entered.connect(_on_body_entered)

func _process(delta):
    position += direction * speed * delta
    elapsed += delta
    if elapsed >= lifetime:
        queue_free()

func _on_body_entered(body):
    if body.is_in_group("enemies") and body not in hit_enemies:
        hit_enemies.append(body)
        body.take_damage(damage)
        pierce -= 1
        if pierce <= 0:
            queue_free()
```

### scenes/Projectile.tscn 구조
```
Projectile (Area2D) — scripts/Projectile.gd
├── CollisionShape2D (CircleShape2D, radius=6)
└── Sprite2D (노란색 원형 placeholder)
```

## Weapon 씬 없이 Player에 붙이는 방법

Weapon.gd는 씬 없이 스크립트만 존재. Player.tscn의 WeaponMount 노드에
코드로 인스턴스화하여 추가:

Player.gd의 `_ready()`에서:
```gdscript
var weapon = load("res://scripts/Weapon.gd").new()
$WeaponMount.add_child(weapon)
```

## 완료 후

1. `TaskUpdate("5", status="completed")` 호출
2. 완료 보고 형식으로 오케스트레이터에게 보고
