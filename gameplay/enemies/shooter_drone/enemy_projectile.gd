extends Area3D

const SPEED    := 10.0
const LIFETIME := 3.5

var direction: Vector3 = Vector3.FORWARD
var damage:    int     = 15

var _elapsed: float = 0.0


func _process(delta: float) -> void:
	_elapsed += delta
	if _elapsed >= LIFETIME:
		queue_free()
		return
	position += direction * SPEED * delta


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("enemy"):
		return  # pass through other enemies
	if body.is_in_group("damageable"):
		(body.get_node("DamageableComponent") as DamageableComponent).take_damage(damage)
	queue_free()
