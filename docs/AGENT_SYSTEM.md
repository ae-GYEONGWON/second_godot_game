# 에이전트 시스템 규칙

## 모든 에이전트 공통 규칙

1. **시작 전**: `docs/DESIGN.md` 반드시 먼저 읽을 것
2. **작업 중**: 할당된 파일만 수정, 타 에이전트 영역 침범 금지
3. **완료 후**: 아래 완료 보고 형식으로 오케스트레이터에게 보고
4. **검증 우선**: 파일 생성 후 문법 오류 없는지 자체 검토

## 완료 보고 형식

```
[TASK 완료 보고]
에이전트: [이름]
태스크: [번호]
생성 파일:
  - [파일 경로 1]
  - [파일 경로 2]
주요 구현 내용:
  - [항목 1]
  - [항목 2]
오케스트레이터 체크 요청: ORCHESTRATOR.md Task [번호] 체크리스트 확인 바람
```

## 에이전트별 담당 영역

### design-agent
- 입력: ORCHESTRATOR.md의 MVP 범위
- 출력: `docs/DESIGN.md` (전체 시스템 명세)
- 금지: 코드 작성

### core-agent
- 담당 파일: `project.godot`, `scenes/Main.tscn`, `scripts/GameManager.gd`, `scripts/XPGem.gd`
- 역할: 씬 트리 루트, 글로벌 게임 상태 관리, XP 젬

### player-agent
- 담당 파일: `scenes/Player.tscn`, `scripts/Player.gd`
- 역할: 이동, HP, 무기 마운트 포인트

### enemy-agent
- 담당 파일: `scenes/Enemy.tscn`, `scripts/Enemy.gd`, `scripts/EnemySpawner.gd`
- 역할: 적 AI, 웨이브 스폰 로직

### weapon-agent
- 담당 파일: `scenes/Projectile.tscn`, `scripts/Projectile.gd`, `scripts/Weapon.gd`
- 역할: 투사체, 자동 타게팅, 무기 레벨업 스탯

### ui-agent
- 담당 파일: `scenes/ui/HUD.tscn`, `scripts/HUD.gd`, `scenes/ui/LevelUpScreen.tscn`, `scripts/LevelUpScreen.gd`, `scenes/ui/GameOver.tscn`, `scripts/GameOver.gd`
- 역할: 모든 UI 씬 및 스크립트

## Godot 코드 규칙

- Godot 4.x GDScript 문법 사용 (`@export`, `@onready` 등)
- 씬 파일(.tscn)은 텍스트 형식으로 직접 작성
- `autoload`는 GameManager만 사용
- 시그널로 시스템 간 통신 (직접 참조 최소화)
- 모든 노드는 코드로 생성/설정 (에디터 의존 금지)
