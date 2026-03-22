# MISTAKES.md — 실수 및 해결책 로그

## 형식
각 항목: [Task번호] 실수 내용 → 해결책

---

## Task 1 (설계)
- 현재 기록된 실수 없음

## Task 2 (핵심 구조)
- 없음

## Task 3 (플레이어)
- [수정됨] Player.tscn에 사용하지 않는 SubResource("CircleShape2D_2") 선언
  → load_steps=5에서 4로 줄이고 불필요한 리소스 제거

## Task 4 (적)
- 없음

## Task 5 (무기)
- 없음

## Task 6 (UI)
- 없음

## Task 7 (통합 검증)
- [수정됨] GameManager._check_level_up()에서 while 루프 사용 시 같은 프레임에
  레벨업 시그널이 여러 번 발생하여 레벨업 화면이 중첩될 수 있음
  → while → if 로 변경, 옵션 선택 후 Main.gd에서 _check_level_up() 재호출

- [설계 참고] Projectile은 Area2D이지만 _physics_process에서
  global_position += 방식으로 이동하므로 move_and_slide() 없이도 정상 작동

- [설계 참고] 게임 일시정지 시 PROCESS_MODE_ALWAYS인 노드
  (GameManager, LevelUpScreen, HUD, GameOver)는 계속 실행됨 — 의도된 동작
