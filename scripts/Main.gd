extends Node2D

# ============================================================
# Main.gd — 씬 진입점, 모든 하위 시스템 초기화
# ============================================================

const PlayerScene = preload("res://scenes/Player.tscn")
const EnemySpawnerScene = preload("res://scenes/EnemySpawner.tscn")
const HUDScene = preload("res://scenes/ui/HUD.tscn")
const LevelUpScreenScene = preload("res://scenes/ui/LevelUpScreen.tscn")
const GameOverScene = preload("res://scenes/ui/GameOver.tscn")

var player: Node2D
var enemy_spawner: Node2D
var hud: CanvasLayer
var level_up_screen: CanvasLayer
var game_over_screen: CanvasLayer

var enemies_container: Node2D
var projectiles_container: Node2D
var xp_gems_container: Node2D


func _ready() -> void:
	enemies_container = $GameWorld/Enemies
	projectiles_container = $GameWorld/Projectiles
	xp_gems_container = $GameWorld/XPGems

	# 플레이어 생성
	player = PlayerScene.instantiate()
	player.position = Vector2(640, 360)
	$GameWorld.add_child(player)

	# EnemySpawner 생성
	enemy_spawner = EnemySpawnerScene.instantiate()
	$GameWorld.add_child(enemy_spawner)
	enemy_spawner.setup(player, enemies_container)

	# HUD
	hud = HUDScene.instantiate()
	$UI.add_child(hud)

	# LevelUpScreen
	level_up_screen = LevelUpScreenScene.instantiate()
	level_up_screen.visible = false
	$UI.add_child(level_up_screen)

	# GameOver
	game_over_screen = GameOverScene.instantiate()
	game_over_screen.visible = false
	$UI.add_child(game_over_screen)

	# 시그널 연결
	GameManager.game_over.connect(_on_game_over)
	GameManager.level_up.connect(_on_level_up)
	level_up_screen.option_selected.connect(_on_level_up_option)

	# 플레이어 무기에 컨테이너 참조 전달
	if player.has_node("WeaponMount/Weapon"):
		var weapon = player.get_node("WeaponMount/Weapon")
		weapon.projectiles_container = projectiles_container

	# HUD에 플레이어 참조 전달
	hud.setup(player)


func _on_game_over(won: bool) -> void:
	game_over_screen.visible = true
	game_over_screen.show_result(won, GameManager.game_time, GameManager.current_level)


func _on_level_up(_new_level: int) -> void:
	# 레벨업 화면 표시
	level_up_screen.visible = true
	level_up_screen.show_options()


func _on_level_up_option(option_type: String) -> void:
	level_up_screen.visible = false
	GameManager.set_paused(false)

	match option_type:
		"damage_up":
			if player.has_node("WeaponMount/Weapon"):
				player.get_node("WeaponMount/Weapon").damage += 10
		"speed_up":
			player.speed += 30.0
		"hp_restore":
			player.heal(30)

	# 남은 XP로 추가 레벨업이 가능하면 다시 체크
	GameManager._check_level_up()
