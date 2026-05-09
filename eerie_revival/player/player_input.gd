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
	"""处理射击输入 - 支持方向键和鼠标"""
	var shoot_direction = Vector2.ZERO

	# 方向键射击
	var keyboard_direction = Input.get_vector(
		"player_shoot_left", "player_shoot_right",
		"player_shoot_up", "player_shoot_down"
	)
	if keyboard_direction.length() > 0:
		shoot_direction = keyboard_direction

	# 鼠标射击（鼠标左键）
	if Input.is_action_pressed("fire"):
		var player_char = get_parent()
		if player_char:
			var mouse_pos = player_char.get_global_mouse_position()
			shoot_direction = player_char.global_position.direction_to(mouse_pos)

	if shoot_direction.length() > 0:
		action.aiming_direction = shoot_direction
		action.shoot = true
