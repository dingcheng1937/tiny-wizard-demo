extends Node2D
## 诡异复苏 - 主场景控制器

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
		printerr("[EerieRevival] 没有找到 Rooms 节点")
		return

	for room in rooms_node.get_children():
		if room.has_signal("door_entered"):
			room.door_entered.connect(_on_door_entered)

		var room_pos = Vector2i(room.global_position / Room.ROOM_SIZE)
		rooms[room_pos] = room

	if rooms.size() > 0:
		_current_room = rooms.values()[0]
		_current_room.enter_room()
		_update_camera_to_room(_current_room)


func _on_door_entered(direction: Vector2) -> void:
	"""处理进入门的逻辑"""
	if _current_room == null:
		return

	var current_pos = Vector2i(_current_room.global_position / Room.ROOM_SIZE)
	var next_pos = current_pos + Vector2i(direction)

	if rooms.has(next_pos):
		_enter_room(rooms[next_pos], direction)


func _enter_room(room: Node2D, direction: Vector2) -> void:
	"""进入指定房间"""
	_current_room = room
	_update_camera_to_room(room)

	if room.has_method("get_spawning_point"):
		var spawn = room.get_spawning_point(direction)
		if spawn:
			player.global_position = spawn.global_position

	room.enter_room()


func _update_camera_to_room(room: Node2D) -> void:
	"""更新相机位置到房间中心"""
	if room.has_method("get_room_rect"):
		var rect = room.get_room_rect()
		camera.position = rect.position + rect.size / 2