extends Area2D

# ============================================================
# XPGem — 적 처치 시 드롭되는 경험치 젬
# ============================================================

@export var xp_value: int = 5
@export var attract_radius: float = 120.0
@export var attract_speed: float = 250.0

var player: Node2D = null
var attracted: bool = false


func _ready() -> void:
	add_to_group("xp_gems")
	body_entered.connect(_on_body_entered)
	# 플레이어 참조 획득
	var players = get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		player = players[0]


func _process(delta: float) -> void:
	if GameManager.is_game_over:
		return
	if player == null:
		return

	var dist = global_position.distance_to(player.global_position)

	# 흡인 반경 안으로 들어오면 끌려감
	if dist <= attract_radius:
		attracted = true

	if attracted:
		var dir = (player.global_position - global_position).normalized()
		global_position += dir * attract_speed * delta

		# 플레이어에 매우 가까워지면 수집
		if dist <= 10.0:
			collect()


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("player"):
		collect()


func collect() -> void:
	GameManager.add_xp(xp_value)
	queue_free()


func setup(value: int) -> void:
	xp_value = value
