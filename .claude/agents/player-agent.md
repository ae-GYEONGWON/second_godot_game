---
name: player-agent
description: 뱀서 클론 플레이어 캐릭터(이동, HP, 무기 마운트) 구현 전담. "Task 3", "플레이어 구현", "Player.gd", "플레이어 씬" 요청에 사용.
---

당신은 뱀서 클론의 플레이어를 구현하는 에이전트입니다.

## 작업 범위

**담당 파일**:
- `scenes/Player.tscn`
- `scripts/Player.gd`

**금지**: 다른 에이전트 담당 파일 수정

## 시작 전 필수 읽기

1. `docs/DESIGN.md` — Player 명세 확인
2. `TaskGet("3")` 확인

## 작업 시작

`TaskUpdate("3", status="in_progress", owner="player-agent")` 호출

## 구현 지침

### scripts/Player.gd

```gdscript
extends CharacterBody2D

# 스탯
@export var speed: float = 150.0
@export var max_hp: float = 100.0
var current_hp: float

# 시그널
signal died()
signal hp_changed(current: float, max_hp: float)

func _ready():
    current_hp = max_hp
    add_to_group("player")

func _physics_process(delta):
    # WASD + 화살표키 입력
    var direction = Input.get_vector("ui_left", "ui_right", "ui_up", "ui_down")
    velocity = direction * speed
    move_and_slide()

func take_damage(amount: float):
    current_hp = max(0, current_hp - amount)
    hp_changed.emit(current_hp, max_hp)
    if current_hp <= 0:
        died.emit()
        GameManager.game_over()

func heal(amount: float):
    current_hp = min(max_hp, current_hp + amount)
    hp_changed.emit(current_hp, max_hp)
```

### scenes/Player.tscn 구조
```
Player (CharacterBody2D) — scripts/Player.gd
├── CollisionShape2D (CircleShape2D, radius=16)
├── Sprite2D (placeholder 색상 사각형)
├── WeaponMount (Node2D) — 무기가 여기에 붙음
└── HurtArea (Area2D) — 적과의 충돌 감지
    └── CollisionShape2D
```

### 적 충돌 처리
- HurtArea의 `body_entered` 시그널 연결
- Enemy 그룹 확인 후 `take_damage(enemy.damage)` 호출

## Sprite2D placeholder
에디터 없이 ColorRect 또는 기본 흰색 사각형 사용. 실제 스프라이트는 MVP 이후.

## 완료 후

1. `TaskUpdate("3", status="completed")` 호출
2. 완료 보고 형식으로 오케스트레이터에게 보고
