extends BaseEnemy
class_name ViralDrone

const MOVE_SPEED      := 1.75
const CONTACT_DAMAGE  := 10
const DAMAGE_COOLDOWN := 1.0

var _target: Node3D = null
var _damage_timer: float = 0.0


func _ready() -> void:
	super._ready()
	_target = get_tree().get_first_node_in_group("tower")


func _tick(delta: float) -> void:
	_handle_movement()
	_handle_contact_damage(delta)


func _handle_movement() -> void:
	if not _target:
		return
	var dir := _target.global_position - global_position
	dir.y = 0.0
	if dir.length_squared() > 0.01:
		var normalized_dir := dir.normalized()
		velocity.x = normalized_dir.x * MOVE_SPEED
		velocity.z = normalized_dir.z * MOVE_SPEED


func _handle_contact_damage(delta: float) -> void:
	_damage_timer -= delta
	if _damage_timer > 0.0:
		return
	for i in get_slide_collision_count():
		var collider := get_slide_collision(i).get_collider()
		if collider.is_in_group("damageable") and not collider.is_in_group("enemy"):
			(collider.get_node("DamageableComponent") as DamageableComponent).take_damage(CONTACT_DAMAGE)
			_damage_timer = DAMAGE_COOLDOWN
			break
