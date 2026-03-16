extends BaseEnemy
class_name VolatileDrone

const MOVE_SPEED := 1.25

@export var detection_range:  float = 5.0
@export var countdown_time:   float = 2.5
@export var explosion_radius: float = 4.5
@export var explosion_damage: int   = 35
@export var knockback_force:  float = 12.0

enum State { MOVING, PRIMING }

var _state:       State   = State.MOVING
var _countdown:   float   = 0.0
var _move_target: Node3D  = null
var _exploded:    bool    = false


func _ready() -> void:
	super._ready()
	_move_target = get_tree().get_first_node_in_group("tower")


func _tick(delta: float) -> void:
	match _state:
		State.MOVING:  _tick_moving()
		State.PRIMING: _tick_priming(delta)


func _tick_moving() -> void:
	var trigger := _nearest_in_range()
	if trigger:
		_state     = State.PRIMING
		_countdown = countdown_time
		velocity.x = 0.0
		velocity.z = 0.0
		return
	if _move_target and is_instance_valid(_move_target):
		var dir := (_move_target.global_position - global_position)
		dir.y = 0.0
		if dir.length_squared() > 0.01:
			var d := dir.normalized()
			velocity.x = d.x * MOVE_SPEED
			velocity.z = d.z * MOVE_SPEED


func _tick_priming(delta: float) -> void:
	velocity.x = 0.0
	velocity.z = 0.0
	_countdown -= delta
	if _countdown <= 0.0:
		_explode()


func _nearest_in_range() -> Node3D:
	var player := get_tree().get_first_node_in_group("player")
	var tower  := get_tree().get_first_node_in_group("tower")
	var p_dist := INF if not is_instance_valid(player) else global_position.distance_to(player.global_position)
	var t_dist := INF if not is_instance_valid(tower)  else global_position.distance_to(tower.global_position)
	if p_dist <= detection_range and p_dist <= t_dist: return player
	if t_dist <= detection_range: return tower
	return null


func _should_ragdoll() -> bool:
	return false  # volatile blows up — no sliding ragdoll


func _spawn_death_vfx() -> void:
	if _exploded:
		return  # big burst already spawned inside _explode()
	var burst := EnemyDeathBurst.new()
	burst.particle_count = 25
	burst.burst_radius   = 1.2
	burst.tint           = Color(1.0, 0.55, 0.1)
	get_parent().add_child(burst)
	burst.global_position = global_position
	burst.play()
	CameraShake.add_trauma(0.35)


func _explode() -> void:
	_exploded = true
	var pos := global_position
	# Damage all damageable non-enemies in radius
	for body in get_tree().get_nodes_in_group("damageable"):
		if not is_instance_valid(body) or body.is_in_group("enemy"):
			continue
		if body.global_position.distance_to(pos) <= explosion_radius:
			(body.get_node("DamageableComponent") as DamageableComponent).take_damage(explosion_damage)
	# Knockback: player and enemies
	_knockback_group("player", pos)
	_knockback_group("enemy",  pos)
	# Big explosion VFX
	var burst := EnemyDeathBurst.new()
	burst.particle_count = 35
	burst.burst_radius   = 1.5
	burst.tint           = Color(1.0, 0.6, 0.1)
	get_parent().add_child(burst)
	burst.global_position = pos
	burst.play()
	CameraShake.add_trauma(0.45)
	# Trigger the normal death path so the wave spawner decrements its count.
	# base_enemy._on_died() will call queue_free() — do NOT call it here too.
	health_component.force_kill()


func _knockback_group(group: String, from: Vector3) -> void:
	for node in get_tree().get_nodes_in_group(group):
		if node == self or not is_instance_valid(node):
			continue
		var dist : float = node.global_position.distance_to(from)
		if dist > explosion_radius:
			continue
		var dir : Vector3 = (node.global_position - from)
		dir.y = 0.0
		if dir.length_squared() < 0.01:
			dir = Vector3.RIGHT
		dir = dir.normalized()
		dir.y = 0.3
		var strength := knockback_force * (1.0 - dist / explosion_radius)
		(node as CharacterBody3D).velocity += dir.normalized() * strength
