extends Area3D

const SPEED          := 22.0
const LIFETIME       := 2.0
const KNOCKBACK_BASE := 3.5

var damage:    int     = 20
var direction: Vector3 = Vector3.FORWARD

var _elapsed: float = 0.0


func _process(delta: float) -> void:
	_elapsed += delta
	if _elapsed >= LIFETIME:
		queue_free()
		return
	position += direction * SPEED * delta


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group("damageable"):
		(body.get_node("DamageableComponent") as DamageableComponent).take_damage(damage)
		RunStats.damage_dealt += damage
		if body.is_in_group("enemy"):
			var kb_force := KNOCKBACK_BASE + damage * 0.04
			body.apply_knockback(direction, kb_force)
		var impact := BulletImpact.new()
		get_parent().add_child(impact)
		impact.global_position = global_position
		impact.play()
	queue_free()
