extends BaseEnemy
class_name ShooterDrone

const MOVE_SPEED := 1.0

@export var detection_range: float = 8.0
@export var shot_damage:     int   = 15
@export var shot_interval:   float = 1.8

enum State { MOVING, SHOOTING }

var _state:       State  = State.MOVING
var _shot_timer:  float  = 0.0
var _move_target: Node3D = null


func _ready() -> void:
	super._ready()
	_move_target = get_tree().get_first_node_in_group("tower")


func _tick(delta: float) -> void:
	match _state:
		State.MOVING:   _tick_moving()
		State.SHOOTING: _tick_shooting(delta)


func _tick_moving() -> void:
	var target := _get_target()
	if target:
		_state      = State.SHOOTING
		_shot_timer = 0.0  # fire immediately on entering shooting state
		velocity.x  = 0.0
		velocity.z  = 0.0
		return
	if _move_target and is_instance_valid(_move_target):
		var dir := (_move_target.global_position - global_position)
		dir.y = 0.0
		if dir.length_squared() > 0.01:
			var d := dir.normalized()
			velocity.x = d.x * MOVE_SPEED
			velocity.z = d.z * MOVE_SPEED


func _tick_shooting(delta: float) -> void:
	velocity.x = 0.0
	velocity.z = 0.0
	var target := _get_target()
	if not target:
		_state = State.MOVING
		return
	_shot_timer -= delta
	if _shot_timer <= 0.0:
		_shot_timer = shot_interval
		_fire_at(target)


func _get_target() -> Node3D:
	var player := get_tree().get_first_node_in_group("player")
	var tower  := get_tree().get_first_node_in_group("tower")
	var p_dist := INF if not is_instance_valid(player) else global_position.distance_to(player.global_position)
	var t_dist := INF if not is_instance_valid(tower)  else global_position.distance_to(tower.global_position)
	if p_dist <= detection_range and p_dist <= t_dist: return player
	if t_dist <= detection_range: return tower
	return null


func _fire_at(target: Node3D) -> void:
	var dir := (target.global_position - global_position)
	dir.y = 0.0
	if dir.length_squared() < 0.01:
		return
	var projectile: Area3D = Prefabs.enemy_projectile_prefab.instantiate()
	projectile.direction = dir.normalized()
	projectile.damage    = shot_damage
	get_parent().add_child(projectile)
	projectile.global_position = global_position + Vector3(0.0, 0.9, 0.0)
