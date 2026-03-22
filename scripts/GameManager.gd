extends Node

# ============================================================
# GameManager — autoload 싱글톤
# 전역 게임 상태 관리: XP, 레벨, 시간, 게임오버
# ============================================================

signal game_over(won: bool)
signal level_up(new_level: int)
signal xp_gained(amount: int)

const WIN_TIME: float = 30.0

var score: int = 0
var current_level: int = 1
var current_xp: int = 0
var xp_to_next_level: int = 10
var game_time: float = 0.0
var is_game_over: bool = false
var is_paused: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS


func _process(delta: float) -> void:
	if is_game_over or is_paused:
		return
	game_time += delta
	if game_time >= WIN_TIME:
		end_game(true)


func add_xp(amount: int) -> void:
	if is_game_over:
		return
	current_xp += amount
	emit_signal("xp_gained", amount)
	_check_level_up()


func _check_level_up() -> void:
	# 레벨업이 여러 번 중첩되어도 한 번씩만 처리
	if current_xp >= xp_to_next_level:
		current_xp -= xp_to_next_level
		current_level += 1
		xp_to_next_level = _calc_xp_for_level(current_level)
		emit_signal("level_up", current_level)
		# 남은 XP는 다음 레벨업 화면 닫힌 후 다시 체크됨


func _calc_xp_for_level(level: int) -> int:
	# 레벨별 필요 XP: 10, 20, 35, 55, 80, ...
	match level:
		2: return 10
		3: return 20
		4: return 35
		5: return 55
		_: return 55 + (level - 5) * 20


func end_game(won: bool) -> void:
	if is_game_over:
		return
	is_game_over = true
	get_tree().paused = true
	emit_signal("game_over", won)


func set_paused(value: bool) -> void:
	is_paused = value
	get_tree().paused = value


func restart() -> void:
	is_game_over = false
	is_paused = false
	score = 0
	current_level = 1
	current_xp = 0
	xp_to_next_level = 10
	game_time = 0.0
	get_tree().paused = false
	get_tree().reload_current_scene()
