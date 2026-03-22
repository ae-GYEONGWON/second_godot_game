# 오케스트레이터 제어 문서 — 뱀서 클론 MVP

## 당신의 역할
당신(사용자)은 오케스트레이터입니다. 이 문서를 기반으로 에이전트에게 명령을 내리고, 결과를 검토합니다.

## 에이전트 목록

| 에이전트 | 역할 | 호출 방법 |
|----------|------|-----------|
| **design-agent** | MVP 설계 문서 작성 | `docs/DESIGN.md` 생성 |
| **core-agent** | project.godot, Main 씬, GameManager | Task #2 |
| **player-agent** | Player 씬 + 스크립트 | Task #3 |
| **enemy-agent** | Enemy + EnemySpawner | Task #4 |
| **weapon-agent** | Projectile + 무기 시스템 | Task #5 |
| **ui-agent** | HUD, LevelUp, GameOver | Task #6 |

## 진행 순서 (의존성)

```
Task 1: design-agent (설계)
    ↓
Task 2: core-agent (프로젝트 기반)
    ↓
Task 3, 4, 5: player/enemy/weapon-agent (병렬 가능)
    ↓
Task 6: ui-agent (UI)
    ↓
Task 7: integration-check (오케스트레이터 직접 검증)
```

## 오케스트레이터 체크리스트

각 에이전트 완료 후 확인:
- [ ] Task 1: `docs/DESIGN.md` 존재 + 모든 시스템 명세 포함
- [ ] Task 2: `project.godot`, `scenes/Main.tscn`, `scripts/GameManager.gd` 존재
- [ ] Task 3: `scenes/Player.tscn`, `scripts/Player.gd` 존재
- [ ] Task 4: `scenes/Enemy.tscn`, `scripts/Enemy.gd`, `scripts/EnemySpawner.gd` 존재
- [ ] Task 5: `scenes/Projectile.tscn`, `scripts/Projectile.gd`, `scripts/Weapon.gd` 존재
- [ ] Task 6: `scenes/ui/HUD.tscn`, `scenes/ui/LevelUpScreen.tscn`, `scenes/ui/GameOver.tscn` 존재
- [ ] Task 7: 고도 에디터에서 실행 시 기본 플레이 가능

## 에이전트 지시 템플릿

에이전트를 호출할 때 이 형식을 사용:

```
[에이전트명]에게 Task [번호]를 수행하도록 지시해줘.
작업 완료 후 반드시 ORCHESTRATOR.md의 체크리스트 항목을 확인하고 결과를 보고해.
```

## MVP 범위 (변경 불가)

- 플레이어: WASD 이동, 자동 공격, HP 바
- 무기: 기본 투사체 1종 (자동 가장 가까운 적 타격)
- 적: 플레이어 추적, 웨이브 스폰 (시간 기반 난이도 증가)
- XP: 적 처치 시 젬 드롭, 수집 시 레벨업 진행
- 레벨업: 카드 3장 선택 (데미지 up / 속도 up / HP 회복)
- UI: 시간, HP, XP 바, 레벨업 화면, 게임오버 화면
- 기술 스택: Godot 4.x, GDScript 전용, 에디터 최소 사용
