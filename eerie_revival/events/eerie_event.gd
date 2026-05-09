class_name EerieEvent
extends Node2D
## 诡异事件系统
## 触发特定条件时会激活诡异效果，影响玩家和环境

enum EventType { TOUCH_ITEM, ENTER_AREA, TIME_TRIGGER, POLLUTION_TRIGGER }
enum EventSeverity { MINOR, MODERATE, MAJOR, CRITICAL }

signal event_triggered(event: EerieEvent)
signal event_ended(event: EerieEvent)

@export var event_name: String = "未知诡异事件"
@export var event_type: EventType = EventType.TOUCH_ITEM
@export var severity: EventSeverity = EventSeverity.MINOR
@export var description: String = ""

# 事件效果
@export var sanity_damage: float = 0.0
@export var pollution_increase: int = 0
@export var duration: float = 5.0

# 触发条件
@export var trigger_once: bool = true
@export var trigger_distance: float = 50.0

var is_active: bool = false
var has_triggered: bool = false
var time_remaining: float = 0.0


func _ready() -> void:
	_setup_trigger()


func _setup_trigger() -> void:
	"""根据事件类型设置触发机制"""
	match event_type:
		EventType.TOUCH_ITEM:
			# 等待玩家进入触发区域
			if has_node("TriggerArea"):
				var area = $TriggerArea as Area2D
				area.body_entered.connect(_on_trigger_area_entered)

		EventType.ENTER_AREA:
			# 与 TOUCH_ITEM 类似，但持续检测
			if has_node("TriggerArea"):
				var area = $TriggerArea as Area2D
				area.body_entered.connect(_on_trigger_area_entered)

		EventType.TIME_TRIGGER:
			# 定时触发
			set_process(true)

		EventType.POLLUTION_TRIGGER:
			# 由污染等级触发，需要在游戏中检测
			pass


func _process(delta: float) -> void:
	"""处理时间触发和事件持续"""
	if event_type == EventType.TIME_TRIGGER and not has_triggered:
		# TODO: 实现定时触发逻辑
		pass

	if is_active:
		time_remaining -= delta
		if time_remaining <= 0:
			end_event()


func trigger_event(player: Node2D) -> void:
	"""触发诡异事件"""
	if trigger_once and has_triggered:
		return

	has_triggered = true
	is_active = true
	time_remaining = duration

	print("[EerieEvent] 触发事件: ", event_name)

	# 应用效果到玩家
	if player and player.has_method("modify_pollution"):
		player.modify_pollution(pollution_increase)

	if player and player.has_signal("sanity_changed"):
		# 通过信号或直接调用减少理智
		if player.has_method("_modify_sanity"):
			player._modify_sanity(-sanity_damage)

	# 应用视觉/环境效果
	_apply_effects()

	event_triggered.emit(self)


func end_event() -> void:
	"""结束事件"""
	is_active = false
	print("[EerieEvent] 事件结束: ", event_name)

	# 清除效果
	_clear_effects()

	event_ended.emit(self)


func _apply_effects() -> void:
	"""应用视觉效果"""
	# TODO: 根据severity添加不同强度的视觉效果
	# MINOR: 轻微屏幕抖动
	# MODERATE: 屏幕扭曲、色彩变化
	# MAJOR: 幻觉、幽灵图像
	# CRITICAL: 强烈扭曲、声音效果
	pass


func _clear_effects() -> void:
	"""清除视觉效果"""
	# TODO: 清除所有视觉效果
	pass


func _on_trigger_area_entered(body: Node2D) -> void:
	"""触发区域检测到玩家"""
	if body is QuiverCharacter or body.has_signal("sanity_changed"):
		trigger_event(body)