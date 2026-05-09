class_name Room
extends Node2D
## 诡异复苏 - 房间系统

enum Direction { RIGHT, DOWN, LEFT, UP }
enum Status { UNEXPLORED, EXPLORED, CORRUPTED }

const ROOM_SIZE := Vector2(1024, 600)

const OPEN_DOORS = [
	preload("res://tiny_wizard/assets/placeholder_art/doors/right_door.png"),
	preload("res://tiny_wizard/assets/placeholder_art/doors/down_door.png"),
	preload("res://tiny_wizard/assets/placeholder_art/doors/left_door.png"),
	preload("res://tiny_wizard/assets/placeholder_art/doors/up_door.png"),
]

const CLOSED_DOORS = [
	preload("res://tiny_wizard/assets/placeholder_art/doors/right_door_closed.png"),
	preload("res://tiny_wizard/assets/placeholder_art/doors/down_door_closed.png"),
	preload("res://tiny_wizard/assets/placeholder_art/doors/left_door_closed.png"),
	preload("res://tiny_wizard/assets/placeholder_art/doors/up_door_closed.png"),
]

var room_pos := Vector2i.ZERO
var status := Status.UNEXPLORED

signal door_entered(direction: Vector2)
signal room_cleared(room: Node2D)

var doors: Array = []
var spawn_points: Array = []

@export var hide_right_door := false
@export var hide_down_door := false
@export var hide_left_door := false
@export var hide_up_door := false


func _ready() -> void:
	_setup_doors()
	_setup_spawn_points()
	update_doors()


func _setup_doors() -> void:
	if not has_node("Doors"):
		return
	var doors_node = $Doors
	for door_name in ["RightDoor", "DownDoor", "LeftDoor", "UpDoor"]:
		var door = doors_node.get_node_or_null(door_name)
		if door:
			doors.append(door)
			# 连接门的进入信号
			var area = door.get_node_or_null("Area2D")
			if area:
				var dir = doors.size() - 1
				area.body_entered.connect(_on_door_body_entered.bind(dir))


func _setup_spawn_points() -> void:
	for spawn_name in ["RightSpawn", "DownSpawn", "LeftSpawn", "UpSpawn"]:
		var spawn = get_node_or_null(spawn_name)
		if spawn:
			spawn_points.append(spawn)


func _on_door_body_entered(body: Node2D, direction: int) -> void:
	if body.is_in_group("player"):
		var dir_vector = _index_to_direction(direction)
		door_entered.emit(dir_vector)


func _index_to_direction(index: int) -> Vector2:
	match index:
		Direction.RIGHT: return Vector2.RIGHT
		Direction.DOWN: return Vector2.DOWN
		Direction.LEFT: return Vector2.LEFT
		Direction.UP: return Vector2.UP
		_: return Vector2.ZERO


func enter_room() -> void:
	status = Status.EXPLORED
	if has_node("Enemies"):
		var enemies = $Enemies.get_children()
		if enemies.size() > 0:
			for i in range(4):
				close_door(i)
			for enemy in enemies:
				enemy.set_deferred("process_mode", Node.PROCESS_MODE_INHERIT)


func get_spawning_point(direction: Vector2) -> Node2D:
	var dir_index = _direction_to_index(direction)
	if dir_index >= 0 and dir_index < spawn_points.size():
		return spawn_points[dir_index]
	return spawn_points[0] if spawn_points.size() > 0 else null


func get_room_rect() -> Rect2:
	return Rect2(global_position, ROOM_SIZE)


func update_doors() -> void:
	if hide_right_door: _hide_door(Direction.RIGHT)
	if hide_down_door: _hide_door(Direction.DOWN)
	if hide_left_door: _hide_door(Direction.LEFT)
	if hide_up_door: _hide_door(Direction.UP)


func close_door(direction: int) -> void:
	if direction >= 0 and direction < doors.size():
		var door = doors[direction]
		if door:
			door.texture = CLOSED_DOORS[direction]
			var locker = door.get_node_or_null("Locker")
			if locker:
				locker.collision_layer = 64  # Walls layer (layer 7)


func open_door(direction: int) -> void:
	if direction >= 0 and direction < doors.size():
		var door = doors[direction]
		if door:
			door.texture = OPEN_DOORS[direction]
			var locker = door.get_node_or_null("Locker")
			if locker:
				locker.collision_layer = 0


func open_all_doors() -> void:
	for i in range(4):
		open_door(i)
	room_cleared.emit(self)


func _hide_door(direction: int) -> void:
	if direction >= 0 and direction < doors.size():
		var door = doors[direction]
		if door:
			var locker = door.get_node_or_null("Locker")
			if locker:
				locker.collision_layer = 0
			door.visible = false


func _direction_to_index(direction: Vector2) -> int:
	if direction.x > 0: return Direction.LEFT
	if direction.y > 0: return Direction.UP
	if direction.x < 0: return Direction.RIGHT
	if direction.y < 0: return Direction.DOWN
	return 0


func _on_enemies_child_exiting_tree(_node: Node) -> void:
	if has_node("Enemies"):
		if $Enemies.get_child_count() == 1:
			open_all_doors()