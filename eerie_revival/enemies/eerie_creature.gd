extends CharacterBody2D
## 诡异生物 - 敌人行为
## 中式恐怖+克苏鲁风格的敌人

const CHANGE_DIRECTION_TIME := 3.0
const DETECTION_RANGE := 200.0

var _direction_timer: float = 0.0
var _random_direction: Vector2 = Vector2.ZERO
var _tracking_direction: Vector2 = Vector2.ZERO
var _attack_cooldown: float = 0.0

@export var move_speed: float = 75.0
@export var chase_speed: float = 120.0
@export var pollution_on_hit: int = 1
@export var attack_damage: int = 1

@onready var sprite: Sprite2D = $Visual/Sprite
@onready var attack_area: Area2D = $AttackArea if has_node("AttackArea") else null


func _ready() -> void:
	_direction_timer = randf() * CHANGE_DIRECTION_TIME
	# 默认休眠，等待房间唤醒
	process_mode = Node.PROCESS_MODE_DISABLED


func _physics_process(delta: float) -> void:
	_update_movement(delta)
	_check_attack(delta)
	move_and_slide()


func _update_movement(delta: float) -> void:
	_direction_timer -= delta
	if _direction_timer <= 0:
		_random_direction = Vector2.RIGHT.rotated(randf() * 2 * PI)
		_direction_timer = CHANGE_DIRECTION_TIME

	var player = _get_nearest_player()
	if player:
		_tracking_direction = global_position.direction_to(player.global_position)
		velocity = (_random_direction * 0.3 + _tracking_direction * 0.7) * chase_speed
	else:
		velocity = _random_direction * move_speed

	# 翻转精灵
	if velocity.x != 0:
		sprite.flip_h = velocity.x < 0


func _get_nearest_player() -> Node2D:
	var players = get_tree().get_nodes_in_group("player")
	if players.is_empty():
		return null
	var nearest: Node2D = null
	var nearest_dist := INF
	for p in players:
		var dist = global_position.distance_to(p.global_position)
		if dist < nearest_dist:
			nearest_dist = dist
			nearest = p
	return nearest


func _check_attack(delta: float) -> void:
	_attack_cooldown -= delta
	if _attack_cooldown > 0:
		return

	if attack_area:
		var bodies = attack_area.get_overlapping_bodies()
		for body in bodies:
			if body.has_method("hit") and body.is_in_group("player"):
				body.hit(attack_damage, global_position.direction_to(body.global_position))
				if body.has_method("modify_pollution"):
					body.modify_pollution(pollution_on_hit)
				_attack_cooldown = 1.0
				break


func _on_attack_area_body_entered(body: Node2D) -> void:
	if body.has_method("hit") and body.is_in_group("player"):
		body.hit(attack_damage, global_position.direction_to(body.global_position))
		if body.has_method("modify_pollution"):
			body.modify_pollution(pollution_on_hit)
		_attack_cooldown = 1.0