extends Node2D
## 诡异复苏 - 主场景控制器
## 管理游戏流程、房间切换和诡异事件

var _current_room: Node2D = null
var rooms: Dictionary = {}

@onready var player: Node2D = $Player
@onready var camera: Camera2D = $Camera2D


func _ready() -> void:
	print("[EerieRevival] 游戏初始化...")
	_setup_rooms()


func _setup_rooms() -> void:
	"""初始化所有房间"""
	var rooms_node = $Rooms
	if not rooms_node:
		return

	for room in rooms_node.get_children():
		# 连接房间信号
		if room.has_signal("door_entered"):
			room.door_entered.connect(_on_door_entered)

		# 记录房间位置
		var room_pos = Vector2i(room.global_position / Room.ROOM_SIZE)
		rooms[room_pos] = room

	# 设置当前房间为第一个房间
	if rooms.size() > 0:
		_current_room = rooms.values()[0]
		_current_room.enter_room()
		_update_camera_to_room(_current_room)


func _on_door_entered(direction: Vector2) -> void:
	"""处理进入门的逻辑"""
	var current_pos = Vector2i(_current_room.global_position / Room.ROOM_SIZE)
	var next_pos = current_pos + Vector2i(direction)

	if rooms.has(next_pos):
		_enter_room(rooms[next_pos], direction)


func _enter_room(room: Node2D, direction: Vector2) -> void:
	"""进入指定房间"""
	_current_room = room
	_update_camera_to_room(room)

	# 设置玩家位置到入口点
	if room.has_method("get_spawning_point"):
		player.global_position = room.get_spawning_point(direction).global_position

	room.enter_room()


func _update_camera_to_room(room: Node2D) -> void:
	"""更新相机位置到房间中心"""
	if room.has_method("get_room_rect"):
		var rect = room.get_room_rect()
		camera.position = rect.position + rect.size / 2
