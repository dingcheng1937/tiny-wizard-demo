extends QuiverCharacterVisual
## Eerie Revival - 玩家视觉控制器
## 使用原项目美术素材，简化版实现

@onready var shadow: Sprite2D = $Shadow
@onready var body: Sprite2D = $Body
@onready var face: Sprite2D = $Face
@onready var hat: Sprite2D = $Hat


func update_visual(action: QuiverCharacterAction) -> void:
	# 根据移动方向翻转角色
	if action.moving_direction.length() > 0:
		var flip = action.moving_direction.x < 0
		body.flip_h = flip
		face.flip_h = flip
		hat.flip_h = flip

	# 根据瞄准方向调整头部朝向
	if action.aiming_direction.length() > 0:
		var flip = action.aiming_direction.x < 0
		face.flip_h = flip
		hat.flip_h = flip