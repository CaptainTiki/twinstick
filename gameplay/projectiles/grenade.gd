extends Node3D
class_name Grenade

const FUSE_TIME     := 1.8
const MAX_DAMAGE    := 75
const MIN_DAMAGE    := 10
const BLAST_RADIUS  := 6.0
const MAX_KNOCKBACK := 22.0
const STUN_DURATION := 2.2
const GRAVITY       := 18.0
const THROW_SPEED   := 13.0
const THROW_ARC     := 5.0   # upward component

var _velocity: Vector3 = Vector3.ZERO
var _elapsed:  float   = 0.0
var _done:     bool    = false


func throw(direction: Vector3) -> void:
	_velocity = direction * THROW_SPEED + Vector3(0.0, THROW_ARC, 0.0)


func _process(delta: float) -> void:
	if _done:
		return
	_elapsed   += delta
	_velocity.y -= GRAVITY * delta
	global_position += _velocity * delta
	# Spin for visual flair
	rotation_degrees.x += 180.0 * delta
	rotation_degrees.z += 120.0 * delta
	if _elapsed >= FUSE_TIME:
		_explode()


func _explode() -> void:
	_done = true
	set_process(false)
	var pos := global_position

	# ── Enemies ────────────────────────────────────────────────────────────────
	for body in get_tree().get_nodes_in_group("enemy"):
		if not is_instance_valid(body):
			continue
		var dist = body.global_position.distance_to(pos)
		if dist > BLAST_RADIUS:
			continue
		var t   = 1.0 - dist / BLAST_RADIUS
		var dmg := int(lerp(float(MIN_DAMAGE), float(MAX_DAMAGE), t))
		var hc  := body.get_node_or_null("HealthComponent") as HealthComponent
		if not hc or hc.current_hp <= 0:
			continue
		RunStats.damage_dealt += dmg
		(body.get_node("DamageableComponent") as DamageableComponent).take_damage(dmg)
		# Knockback always; stun only if enemy survived
		var dir = (body.global_position - pos)
		dir.y = 0.0
		if dir.length_squared() < 0.01:
			dir = Vector3.RIGHT
		dir      = dir.normalized()
		dir.y    = 0.35
		dir      = dir.normalized()
		body.apply_knockback(dir, MAX_KNOCKBACK * t)
		if is_instance_valid(body) and hc.current_hp > 0:
			body.stun(STUN_DURATION * t)

	# ── Damageable non-enemies (tower, player) ─────────────────────────────────
	for body in get_tree().get_nodes_in_group("damageable"):
		if body.is_in_group("enemy") or not is_instance_valid(body):
			continue
		var dist = body.global_position.distance_to(pos)
		if dist > BLAST_RADIUS:
			continue
		var t   = 1.0 - dist / BLAST_RADIUS
		var dmg = int(lerp(float(MIN_DAMAGE), float(MAX_DAMAGE), t))
		(body.get_node("DamageableComponent") as DamageableComponent).take_damage(dmg)

	# ── VFX ────────────────────────────────────────────────────────────────────
	var burst := EnemyDeathBurst.new()
	burst.particle_count = 55
	burst.burst_radius   = 2.2
	burst.tint           = Color(1.0, 0.65, 0.15)
	get_parent().add_child(burst)
	burst.global_position = pos
	burst.play()
	# Outer slow shockwave ring
	var ring_outer := ShockwaveRing.new()
	get_parent().add_child(ring_outer)
	ring_outer.global_position = pos
	ring_outer.play(BLAST_RADIUS * 2.0, Color(1.0, 0.5, 0.1, 0.9), 0.55)
	# Inner fast bright ring
	var ring_inner := ShockwaveRing.new()
	get_parent().add_child(ring_inner)
	ring_inner.global_position = pos
	ring_inner.play(BLAST_RADIUS * 0.8, Color(1.0, 0.95, 0.6, 1.0), 0.22)
	CameraShake.add_trauma(0.65)
	queue_free()
