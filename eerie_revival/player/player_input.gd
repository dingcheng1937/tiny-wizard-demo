extends QuiverCharacterBehavior
## 玩家输入处理
## 处理移动、射击和交互输入

@export var interact_action: String = "interact"


func _physics_process(_delta: float) -> void:
	_handle_movement()
	_handle_shooting()


func _handle_movement() -> void:
	"""处理移动输入"""
	action.moving_direction = Input.get_vector(
		"player_left", "player_right",
		"player_up", "player_down"
	)


func _handle_shooting() -> void:
	"""处理射击输入"""
	var shoot_direction = Input.get_vector(
		"player_shoot_left", "player_shoot_right",
		"player_shoot_up", "player_shoot_down"
	)

	if shoot_direction.length() > 0:
		action.aiming_direction = shoot_direction
		action.shoot = true
