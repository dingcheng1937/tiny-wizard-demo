extends QuiverCharacter
## 诡异复苏 - 玩家角色
## 处理玩家控制、生命系统和诡异污染

@export var gui_path: NodePath

# 理智值系统
@export var max_sanity: float = 100.0
var current_sanity: float = 100.0

# 诡异污染等级
@export var pollution_level: int = 0

signal sanity_changed(new_value: float)
signal pollution_changed(new_level: int)


func _ready() -> void:
	super._ready()
	current_sanity = max_sanity


func hit(damage: int = 1, from: Vector2 = Vector2.ZERO) -> void:
	"""受到伤害"""
	super.hit(damage, from)

	# 受伤时减少理智
	_modify_sanity(-5.0)

	# 播放受伤动画
	if $Visual/AnimationPlayer:
		$Visual/AnimationPlayer.play("Blink")


func _process(_delta: float) -> void:
	"""处理每帧更新"""
	# 持续恢复理智（缓慢）
	if current_sanity < max_sanity:
		_modify_sanity(0.1)


func modify_pollution(amount: int) -> void:
	"""修改污染等级"""
	pollution_level = max(0, pollution_level + amount)
	pollution_changed.emit(pollution_level)

	# 污染等级增加会影响理智上限
	if pollution_level > 0:
		_modify_sanity(-pollution_level * 2.0)


func _modify_sanity(amount: float) -> void:
	"""修改理智值"""
	current_sanity = clamp(current_sanity + amount, 0.0, max_sanity)
	sanity_changed.emit(current_sanity)

	# 理智值过低会触发视觉效果
	if current_sanity < 30.0:
		_apply_low_sanity_effects()


func _apply_low_sanity_effects() -> void:
	"""应用低理智效果"""
	# TODO: 添加屏幕扭曲、幻觉等视觉效果
	pass
