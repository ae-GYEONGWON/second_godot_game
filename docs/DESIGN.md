# DESIGN.md — 뱀서 클론 MVP 설계 문서

## 1. 프로젝트 개요

- **장르**: Vampire Survivors 스타일 탑다운 로그라이트 슈터
- **기술 스택**: Godot 4.x, GDScript 전용
- **MVP 목표**: 30초 생존 게임 — 적 웨이브를 자동 무기로 처치하며 XP를 모아 레벨업
- **에디터 의존 최소화**: 모든 씬은 텍스트(.tscn) 직접 작성, 코드로 노드 설정

---

## 2. 씬 구조

### 파일 경로 목록
```
scenes/
  Main.tscn          — 루트 씬
  Player.tscn        — 플레이어 캐릭터
  Enemy.tscn         — 적 캐릭터
  Projectile.tscn    — 투사체
  XPGem.tscn         — 경험치 젬
  ui/
    HUD.tscn         — 인게임 UI (HP, XP, 타이머)
    LevelUpScreen.tscn — 레벨업 카드 선택
    GameOver.tscn    — 게임오버/승리 화면

scripts/
  GameManager.gd     — autoload 전역 게임 상태
  Player.gd
  Enemy.gd
  EnemySpawner.gd
  Weapon.gd
  Projectile.gd
  XPGem.gd
  HUD.gd
  LevelUpScreen.gd
  GameOver.gd
```

### Main.tscn 씬 트리
```
Main (Node2D)
├── GameWorld (Node2D)         — 게임 오브젝트 컨테이너
│   ├── Player (CharacterBody2D)   — @scripts/Player.gd
│   ├── EnemySpawner (Node2D)      — @scripts/EnemySpawner.gd
│   ├── Enemies (Node2D)           — 적 인스턴스 컨테이너
│   ├── Projectiles (Node2D)       — 투사체 컨테이너
│   └── XPGems (Node2D)            — XP젬 컨테이너
└── UI (CanvasLayer)
    ├── HUD (Control)              — @scripts/HUD.gd
    ├── LevelUpScreen (Control)    — @scripts/LevelUpScreen.gd (hidden)
    └── GameOver (Control)         — @scripts/GameOver.gd (hidden)
```

---

## 3. 노드 타입 명세

| 씬 | 루트 노드 타입 | 주요 자식 노드 |
|----|---------------|---------------|
| Player.tscn | CharacterBody2D | CollisionShape2D, Sprite2D, WeaponMount(Node2D), HealthBar(ProgressBar) |
| Enemy.tscn | CharacterBody2D | CollisionShape2D, Sprite2D |
| Projectile.tscn | Area2D | CollisionShape2D, Sprite2D |
| XPGem.tscn | Area2D | CollisionShape2D, Sprite2D |
| HUD.tscn | CanvasLayer | HPBar, XPBar, TimerLabel, LevelLabel |
| LevelUpScreen.tscn | CanvasLayer | Panel, VBox, Button×3 |
| GameOver.tscn | CanvasLayer | Panel, TitleLabel, StatsLabel, RestartButton |

---

## 4. 충돌 레이어 및 그룹

### 물리 레이어 (collision_layer / collision_mask)
| 객체 | Layer | Mask |
|------|-------|------|
| Player | 1 | 2 (enemies) |
| Enemy | 2 | 1 (player) |
| Projectile | 4 | 2 (enemies) |
| XPGem | 8 | 1 (player) |

### 그룹
- `"player"` — Player 노드
- `"enemies"` — 모든 Enemy 인스턴스
- `"projectiles"` — 모든 Projectile 인스턴스
- `"xp_gems"` — 모든 XPGem 인스턴스

---

## 5. 스크립트 명세

### GameManager.gd (autoload, 싱글톤)
```gdscript
# 클래스명: GameManager
# autoload 이름: GameManager

signals:
  game_over(won: bool)
  level_up(new_level: int)
  xp_gained(amount: int)

variables:
  var score: int = 0
  var current_level: int = 1
  var current_xp: int = 0
  var xp_to_next_level: int = 10
  var game_time: float = 0.0
  var is_game_over: bool = false
  var is_paused: bool = false
  const WIN_TIME: float = 30.0

functions:
  func _process(delta) — game_time 증가, WIN_TIME 도달 시 end_game(true)
  func add_xp(amount: int) — XP 추가, 레벨업 체크
  func _check_level_up() — xp >= xp_to_next_level 시 레벨업 처리
  func end_game(won: bool) — game_over 시그널 발신, 일시정지
  func restart() — 씬 재로드
```

### Player.gd
```gdscript
# extends CharacterBody2D

signals:
  health_changed(current: int, max: int)
  died

variables:
  @export var max_health: int = 100
  var current_health: int
  @export var speed: float = 200.0
  @onready var weapon_mount: Node2D = $WeaponMount
  @onready var health_bar: ProgressBar = $HealthBar
  var is_dead: bool = false

functions:
  func _ready() — 초기화, 그룹 추가("player")
  func _physics_process(delta) — WASD 입력 처리, move_and_slide()
  func take_damage(amount: int) — HP 감소, health_changed 시그널
  func heal(amount: int) — HP 회복
  func _die() — died 시그널, GameManager.end_game(false)
```

### Enemy.gd
```gdscript
# extends CharacterBody2D

signals:
  died(xp_value: int, pos: Vector2)

variables:
  @export var max_health: int = 30
  var current_health: int
  @export var speed: float = 80.0
  @export var damage: int = 10
  @export var xp_value: int = 5
  var player: Node2D = null

functions:
  func _ready() — 초기화, 그룹 추가("enemies"), player 참조 취득
  func _physics_process(delta) — 플레이어 방향으로 이동
  func take_damage(amount: int) — HP 감소, 사망 체크
  func _die() — died 시그널 발신, XPGem 스폰, queue_free()
  func _on_body_entered(body) — Player 충돌 시 damage 적용
```

### EnemySpawner.gd
```gdscript
# extends Node2D

variables:
  @export var enemy_scene: PackedScene
  @export var spawn_radius: float = 400.0
  var spawn_timer: Timer
  var current_wave: int = 0
  var enemies_container: Node2D

wave_config (딕셔너리 배열):
  wave 0 (0-10s):  interval=3.0, count=1, hp=30,  speed=80
  wave 1 (10-20s): interval=2.0, count=2, hp=50,  speed=100
  wave 2 (20-30s): interval=1.0, count=3, hp=80,  speed=120

functions:
  func _ready() — Timer 생성 및 연결
  func _process(delta) — 게임 시간 기반 wave 전환
  func _on_spawn_timer_timeout() — 현재 wave 설정으로 적 스폰
  func _get_spawn_position() -> Vector2 — 플레이어 주변 원형 랜덤 위치
  func _spawn_enemy(config: Dictionary) — 적 인스턴스 생성 및 파라미터 설정
```

### Weapon.gd
```gdscript
# extends Node2D
# Player의 WeaponMount에 자식으로 부착

variables:
  @export var damage: int = 20
  @export var fire_rate: float = 1.0   # 초당 발사 횟수
  @export var projectile_scene: PackedScene
  var fire_timer: float = 0.0
  var current_target: Node2D = null

functions:
  func _process(delta) — fire_timer 감소, 0 이하 시 _fire() 호출
  func _find_nearest_enemy() -> Node2D — "enemies" 그룹에서 최근접 탐색
  func _fire() — current_target 방향으로 투사체 스폰
```

### Projectile.gd
```gdscript
# extends Area2D

variables:
  @export var speed: float = 400.0
  var damage: int = 20
  var direction: Vector2 = Vector2.RIGHT
  var lifetime: float = 3.0

functions:
  func _ready() — 그룹 추가("projectiles"), body_entered 시그널 연결
  func _physics_process(delta) — direction * speed * delta 이동, lifetime 감소
  func _on_body_entered(body) — Enemy이면 take_damage() 호출, queue_free()
  func setup(dir: Vector2, dmg: int) — 발사 방향·데미지 초기화
```

### XPGem.gd
```gdscript
# extends Area2D

variables:
  @export var xp_value: int = 5
  @export var attract_radius: float = 100.0
  @export var attract_speed: float = 200.0
  var player: Node2D = null
  var attracted: bool = false

functions:
  func _ready() — 그룹 추가("xp_gems"), area_entered 연결
  func _process(delta) — attracted 시 플레이어 방향 이동
  func _on_body_entered(body) — Player이면 collect() 호출
  func collect() — GameManager.add_xp(xp_value), queue_free()
```

### HUD.gd
```gdscript
# extends CanvasLayer

@onready nodes:
  var hp_bar: ProgressBar
  var xp_bar: ProgressBar
  var timer_label: Label
  var level_label: Label

functions:
  func _ready() — GameManager 시그널 연결, Player 시그널 연결
  func update_hp(current: int, max_hp: int)
  func update_xp(current: int, max_xp: int)
  func update_timer(time: float) — "TIME: XX.X" 형식
  func update_level(level: int) — "LV. X" 형식
  func _process(delta) — update_timer(GameManager.game_time) 매 프레임
```

### LevelUpScreen.gd
```gdscript
# extends CanvasLayer

signals:
  option_selected(option_type: String)

option_types:
  "damage_up"  — 무기 데미지 +10
  "speed_up"   — 이동 속도 +30
  "hp_restore" — HP 30 회복

functions:
  func show_options() — 씬 표시, 게임 일시정지(get_tree().paused = true)
  func _on_option_pressed(type: String) — option_selected 시그널, 씬 숨김, 재개
```

### GameOver.gd
```gdscript
# extends CanvasLayer

functions:
  func show_result(won: bool, time: float, level: int)
    — won이면 "SURVIVED!" 아니면 "GAME OVER"
    — 생존 시간, 도달 레벨 표시
  func _on_restart_pressed() — GameManager.restart()
```

---

## 6. 게임플레이 흐름

```
[게임 시작]
    │
    ▼
[Main.tscn 로드]
  - Player 생성 (중앙)
  - EnemySpawner 활성화
  - HUD 표시
  - GameManager.game_time = 0
    │
    ▼
[게임 루프]
  ┌─────────────────────────────────┐
  │  매 프레임:                      │
  │  - Player: WASD 이동            │
  │  - Weapon: 자동 적 조준 → 발사  │
  │  - Enemy: 플레이어 추적 → 충돌  │
  │  - EnemySpawner: 웨이브 스폰    │
  │  - GameManager: 시간 카운트     │
  └─────────────────────────────────┘
    │
    ├── [적 처치] → XPGem 드롭 → 플레이어 수집 → XP 획득
    │
    ├── [XP 충족] → LevelUpScreen 표시 → 옵션 선택 → 강화 적용
    │
    ├── [플레이어 HP = 0] → GameOver(패배) 화면
    │
    └── [game_time >= 30초] → GameOver(승리) 화면
```

---

## 7. 웨이브 시스템

| 웨이브 | 시간 구간 | 스폰 간격 | 1회 스폰 수 | 적 HP | 적 속도 |
|--------|----------|-----------|------------|-------|---------|
| 0 | 0 ~ 10s | 3.0초 | 1마리 | 30 | 80 |
| 1 | 10 ~ 20s | 2.0초 | 2마리 | 50 | 100 |
| 2 | 20 ~ 30s | 1.0초 | 3마리 | 80 | 120 |

---

## 8. 레벨업 시스템

| 레벨 | 필요 XP |
|------|--------|
| 1→2 | 10 |
| 2→3 | 20 |
| 3→4 | 35 |
| 4→5 | 55 |
| 5+ | 이전 + 20 |

레벨업 시 카드 3장 중 1개 선택:
- **데미지 UP**: Weapon.damage += 10
- **속도 UP**: Player.speed += 30
- **HP 회복**: Player.heal(30)

---

## 9. 비주얼 (코드 생성)

에디터 없이 코드로 생성하는 간단한 도형:
- Player: 파란색 원형 (Polygon2D 또는 ColorRect)
- Enemy: 빨간색 사각형
- Projectile: 노란색 소형 원
- XPGem: 초록색 소형 다이아몬드

---

## 10. 기술 제약 및 규칙

1. Godot 4.x GDScript 문법만 사용 (`@export`, `@onready`, `super()` 등)
2. `.tscn` 파일은 Godot 텍스트 씬 포맷으로 직접 작성
3. `autoload`는 `GameManager`만 허용
4. 시스템 간 통신은 시그널 우선 (직접 노드 참조 최소화)
5. `process_mode = WHEN_PAUSED`는 UI 씬에만 적용
6. 물리 처리는 `_physics_process`, UI/타이머는 `_process` 사용
