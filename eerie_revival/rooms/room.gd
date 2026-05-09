class_name Room
extends Node2D
## 诡异复苏 - 房间系统
## 管理房间状态、门、敌人和诡异事件

enum Direction { RIGHT, DOWN, LEFT, UP }
enum Status { UNEXPLORED, EXPLORED, CORRUPTED }

const ROOM_SIZE := Vector2(1024, 600)

var room_pos := Vector2i.ZERO
var status := Status.UNEXPLORED

signal door_entered(direction: Vector2)
signal room_cleared(room: Node2D)

@onready var doors: Array = []
@onready var spawn_points: Array = []

# 房间配置
@export var hide_right_door := false
@export var hide_down_door := false
@export var hide_left_door := false
@export var hide_up_door := false


func _ready() -> void:
	_setup_doors()
	_setup_spawn_points()
	update_doors()


func _setup_doors() -> void:
	"""初始化门节点"""
	if has_node("Doors"):
		for door_name in ["RightDoor", "DownDoor", "LeftDoor", "UpDoor"]:
			var door = $Doors.get_node_or_null(door_name)
			if door:
				doors.append(door)


func _setup_spawn_points() -> void:
	"""初始化生成点"""
	for spawn_name in ["RightSpawn", "DownSpawn", "LeftSpawn", "UpSpawn"]:
		var spawn = get_node_or_null(spawn_name)
		if spawn:
			spawn_points.append(spawn)


func enter_room() -> void:
	"""进入房间"""
	status = Status.EXPLORED

	# 激活敌人
	if has_node("Enemies"):
		var enemies = $Enemies.get_children()
		if enemies.size() > 0:
			# 关闭所有门
			for i in range(4):
				close_door(i)

			# 激活敌人
			for enemy in enemies:
				enemy.set_deferred("process_mode", Node.PROCESS_MODE_INHERIT)


func get_spawning_point(direction: Vector2) -> Node2D:
	"""获取进入房间时的生成点"""
	var dir_index = _direction_to_index(direction)
	if dir_index >= 0 and dir_index < spawn_points.size():
		return spawn_points[dir_index]
	return spawn_points[0] if spawn_points.size() > 0 else null


func get_room_rect() -> Rect2:
	"""获取房间矩形区域"""
	return Rect2(global_position, ROOM_SIZE)


func update_doors() -> void:
	"""更新门的状态"""
	if hide_right_door:
		_hide_door(Direction.RIGHT)
	if hide_down_door:
		_hide_door(Direction.DOWN)
	if hide_left_door:
		_hide_door(Direction.LEFT)
	if hide_up_door:
		_hide_door(Direction.UP)


func close_door(direction: int) -> void:
	"""关闭门"""
	if direction >= 0 and direction < doors.size():
		var door = doors[direction]
		if door:
			# 更新视觉和碰撞
			if door.has_node("Collision"):
				door.get_node("Collision").disabled = false
			# TODO: 更新门纹理


func open_door(direction: int) -> void:
	"""打开门"""
	if direction >= 0 and direction < doors.size():
		var door = doors[direction]
		if door:
			if door.has_node("Collision"):
				door.get_node("Collision").disabled = true
			# TODO: 更新门纹理


func open_all_doors() -> void:
	"""打开所有门"""
	for i in range(4):
		open_door(i)
	room_cleared.emit(self)


func _hide_door(direction: int) -> void:
	"""隐藏门"""
	if direction >= 0 and direction < doors.size():
		var door = doors[direction]
		if door:
			door.visible = false


func _direction_to_index(direction: Vector2) -> int:
	"""将方向向量转换为索引"""
	if direction.x > 0:
		return Direction.LEFT  # 从右边进入，生成点在左边
	if direction.y > 0:
		return Direction.UP    # 从下边进入，生成点在上边
	if direction.x < 0:
		return Direction.RIGHT # 从左边进入，生成点在右边
	if direction.y < 0:
		return Direction.DOWN  # 从上边进入，生成点在下边
	return 0


func _on_enemies_child_exiting_tree(_node: Node) -> void:
	"""敌人离开房间时检查是否清空"""
	if has_node("Enemies"):
		if $Enemies.get_child_count() == 1:
			open_all_doors()
