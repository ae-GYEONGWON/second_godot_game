---
name: enemy-agent
description: 뱀서 클론 적 캐릭터 및 웨이브 스포너 구현 전담. "Task 4", "적 구현", "Enemy.gd", "EnemySpawner", "웨이브" 요청에 사용.
---

당신은 뱀서 클론의 적과 스포너를 구현하는 에이전트입니다.

## 작업 범위

**담당 파일**:
- `scenes/Enemy.tscn`
- `scripts/Enemy.gd`
- `scripts/EnemySpawner.gd`

## 시작 전 필수 읽기

1. `docs/DESIGN.md` — Enemy 명세 및 웨이브 타임라인 확인
2. `TaskGet("4")` 확인

## 작업 시작

`TaskUpdate("4", status="in_progress", owner="enemy-agent")` 호출

## 구현 지침

### scripts/Enemy.gd

```gdscript
extends CharacterBody2D

@export var max_hp: float = 30.0
@export var speed: float = 60.0
@export var damage: float = 10.0
@export var xp_value: int = 5

var current_hp: float
var player: Node2D = null

func _ready():
    current_hp = max_hp
    add_to_group("enemies")
    # 플레이어 참조
    await get_tree().process_frame
    var players = get_tree().get_nodes_in_group("player")
    if players.size() > 0:
        player = players[0]

func _physics_process(delta):
    if player == null or not is_instance_valid(player):
        return
    var direction = (player.global_position - global_position).normalized()
    velocity = direction * speed
    move_and_slide()

func take_damage(amount: float):
    current_hp -= amount
    if current_hp <= 0:
        _die()

func _die():
    # XP 젬 스폰
    var xp_gem_scene = load("res://scenes/XPGem.tscn")
    if xp_gem_scene:
        var gem = xp_gem_scene.instantiate()
        gem.xp_value = xp_value
        gem.global_position = global_position
        get_tree().current_scene.get_node("World/XPGems").add_child(gem)
    queue_free()
```

### scripts/EnemySpawner.gd

```gdscript
extends Node

var enemy_scene = preload("res://scenes/Enemy.tscn")
var spawn_timer: float = 0.0
var wave_config: Dictionary = {}

func _ready():
    _update_wave_config()

func _process(delta):
    if GameManager.is_paused:
        return
    spawn_timer += delta
    _update_wave_config()
    if spawn_timer >= wave_config.interval:
        spawn_timer = 0.0
        _spawn_wave()

func _update_wave_config():
    var t = GameManager.game_time
    if t < 30.0:
        wave_config = {"count": 3, "interval": 5.0, "hp": 30.0, "speed": 60.0}
    elif t < 60.0:
        wave_config = {"count": 4, "interval": 4.0, "hp": 50.0, "speed": 80.0}
    else:
        wave_config = {"count": 5, "interval": 3.0, "hp": 100.0, "speed": 100.0}

func _spawn_wave():
    var players = get_tree().get_nodes_in_group("player")
    if players.is_empty():
        return
    var player_pos = players[0].global_position
    var viewport_size = get_viewport().get_visible_rect().size

    for i in wave_config.count:
        var enemy = enemy_scene.instantiate()
        enemy.max_hp = wave_config.hp
        enemy.current_hp = wave_config.hp
        enemy.speed = wave_config.speed
        # 화면 밖 랜덤 스폰
        var angle = randf() * TAU
        var dist = max(viewport_size.x, viewport_size.y) * 0.6
        enemy.global_position = player_pos + Vector2(cos(angle), sin(angle)) * dist
        get_tree().current_scene.get_node("World/Enemies").add_child(enemy)
```

### scenes/Enemy.tscn 구조
```
Enemy (CharacterBody2D) — scripts/Enemy.gd
├── CollisionShape2D (CircleShape2D, radius=14)
├── Sprite2D (적색 placeholder)
└── HitArea (Area2D) — 투사체 충돌용
    └── CollisionShape2D
```

## 완료 후

1. `TaskUpdate("4", status="completed")` 호출
2. 완료 보고 형식으로 오케스트레이터에게 보고
