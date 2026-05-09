extends QuiverCharacterBehavior
## 诡异生物AI
## 中式恐怖+克苏鲁风格的敌人行为

const CHANGE_DIRECTION_TIME := 3.0
const DETECTION_RANGE := 300.0

var _direction_timer: float = 0.0
var _random_direction: Vector2 = Vector2.ZERO
var _tracking_direction: Vector2 = Vector2.ZERO

# 诡异生物特性
@export var creep_speed_multiplier: float = 0.5  # 潜行速度倍数
@export var chase_speed_multiplier: float = 1.5  # 追击速度倍数
@export var pollution_on_hit: int = 1  # 攻击时增加的污染

@onready var player_detector: Node = $PlayerDetector if has_node("PlayerDetector") else null


func _ready() -> void:
	_direction_timer = randf() * CHANGE_DIRECTION_TIME


func _process(delta: float) -> void:
	_update_movement(delta)
	_check_attack()


func _update_movement(delta: float) -> void:
	"""更新移动方向"""
	# 随机移动计时器
	_direction_timer -= delta
	if _direction_timer <= 0:
		_random_direction = Vector2.RIGHT.rotated(randf() * 2 * PI)
		_direction_timer = CHANGE_DIRECTION_TIME

	# 检测玩家
	if _is_player_in_range():
		# 追踪玩家
		var player_pos = _get_player_position()
		_tracking_direction = global_position.direction_to(player_pos)

		# 结合随机移动和追踪
		action.moving_direction = (_random_direction * 0.3 + _tracking_direction * 0.7)
	else:
		# 纯随机移动
		_tracking_direction = Vector2.ZERO
		action.moving_direction = _random_direction


func _is_player_in_range() -> bool:
	"""检测玩家是否在范围内"""
	if player_detector and player_detector.has_method("player_is_in_range"):
		return player_detector.player_is_in_range()

	# 简单的距离检测
	var players = get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		var player = players[0]
		return global_position.distance_to(player.global_position) < DETECTION_RANGE
	return false


func _get_player_position() -> Vector2:
	"""获取玩家位置"""
	if player_detector and player_detector.has_method("get_player_position"):
		return player_detector.get_player_position()

	var players = get_tree().get_nodes_in_group("player")
	if players.size() > 0:
		return players[0].global_position
	return Vector2.ZERO


func _check_attack() -> void:
	"""检查是否可以攻击"""
	# TODO: 实现攻击逻辑
	pass


func on_wall_collision(collision: KinematicCollision2D) -> void:
	"""撞墙时反弹"""
	action.moving_direction = collision.get_normal()
	_random_direction = collision.get_normal()
