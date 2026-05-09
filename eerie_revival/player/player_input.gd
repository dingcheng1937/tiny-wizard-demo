extends QuiverBehavior
## 玩家输入处理
## 处理移动、射击和交互输入

@export var interact_action: String = "interact"


func _physics_process(_delta: float) -> void:
	_handle_movement()
	_handle_shooting()
	_handle_interaction()


func _handle_movement() -> void:
	"""处理移动输入"""
	var direction = Vector2.ZERO

	if Input.is_action_pressed("player_up"):
		direction.y -= 1
	if Input.is_action_pressed("player_down"):
		direction.y += 1
	if Input.is_action_pressed("player_left"):
		direction.x -= 1
	if Input.is_action_pressed("player_right"):
		direction.x += 1

	# 标准化方向向量，避免斜向移动过快
	if direction.length() > 0:
		direction = direction.normalized()

	character.set_move_direction(direction)


func _handle_shooting() -> void:
	"""处理射击输入"""
	var shoot_direction = Vector2.ZERO

	if Input.is_action_pressed("player_shoot_up"):
		shoot_direction.y -= 1
	if Input.is_action_pressed("player_shoot_down"):
		shoot_direction.y += 1
	if Input.is_action_pressed("player_shoot_left"):
		shoot_direction.x -= 1
	if Input.is_action_pressed("player_shoot_right"):
		shoot_direction.x += 1

	if shoot_direction.length() > 0:
		shoot_direction = shoot_direction.normalized()
		character.set_face_direction(shoot_direction)
		character.shoot(shoot_direction)


func _handle_interaction() -> void:
	"""处理交互输入"""
	if Input.is_action_just_pressed(interact_action):
		# TODO: 实现与诡异物品的交互
		pass
