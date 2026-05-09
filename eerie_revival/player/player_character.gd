extends QuiverCharacter
## 诡异复苏 - 玩家角色
## 处理玩家控制、生命系统和诡异污染

# 理智值系统
@export var max_sanity: float = 100.0
var current_sanity: float = 100.0

# 诡异污染等级
@export var pollution_level: int = 0

signal sanity_changed(new_value: float)
signal pollution_changed(new_level: int)


func _ready() -> void:
	current_sanity = max_sanity
	add_to_group("player")


func hit(damage: int = 1, from: Vector2 = Vector2.ZERO) -> void:
	"""受到伤害"""
	super.hit(damage, from)
	modify_sanity(-5.0)


func modify_pollution(amount: int) -> void:
	"""修改污染等级"""
	pollution_level = max(0, pollution_level + amount)
	pollution_changed.emit(pollution_level)

	if pollution_level > 0:
		modify_sanity(-pollution_level * 2.0)


func modify_sanity(amount: float) -> void:
	"""修改理智值"""
	current_sanity = clamp(current_sanity + amount, 0.0, max_sanity)
	sanity_changed.emit(current_sanity)

	if current_sanity < 30.0:
		_apply_low_sanity_effects()


func _apply_low_sanity_effects() -> void:
	"""应用低理智效果"""
	# TODO: 添加屏幕扭曲、幻觉等视觉效果
	pass
