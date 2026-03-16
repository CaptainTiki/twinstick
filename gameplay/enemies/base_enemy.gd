extends CharacterBody3D
class_name BaseEnemy

const GRAVITY := 20.0

@onready var health_component:     HealthComponent     = $HealthComponent
@onready var damageable_component: DamageableComponent = $DamageableComponent

var _dying:       bool  = false
var _stun_timer:  float = 0.0


func _ready() -> void:
	add_to_group("enemy")
	health_component.died.connect(_on_died)
	health_component.damage_received.connect(_on_damage_received)


func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= GRAVITY * delta
	if _dying:
		velocity.x = lerpf(velocity.x, 0.0, delta * 4.0)
		velocity.z = lerpf(velocity.z, 0.0, delta * 4.0)
	elif _stun_timer > 0.0:
		_stun_timer -= delta
		velocity.x = lerpf(velocity.x, 0.0, delta * 8.0)
		velocity.z = lerpf(velocity.z, 0.0, delta * 8.0)
	else:
		_tick(delta)
	move_and_slide()


## Override in subclasses to add movement and behaviour each physics frame.
func _tick(_delta: float) -> void:
	pass


func apply_knockback(dir: Vector3, force: float) -> void:
	if _dying:
		return
	velocity.x += dir.x * force
	velocity.z += dir.z * force


func stun(duration: float) -> void:
	if _dying:
		return
	_stun_timer = maxf(_stun_timer, duration)


func _on_damage_received(amount: int) -> void:
	var ratio := float(amount) / float(health_component.max_hp)
	_spawn_hit_debris(ratio)
	CameraShake.add_trauma(0.12)
	_flash_hit()


func _spawn_hit_debris(damage_ratio: float) -> void:
	var debris := HitDebris.new()
	get_parent().add_child(debris)
	debris.global_position = global_position
	debris.play(damage_ratio)


func _flash_hit() -> void:
	var mesh := _find_mesh(self)
	if not mesh:
		return
	var mat := StandardMaterial3D.new()
	mat.shading_mode               = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color               = Color(1.0, 1.0, 1.0)
	mat.emission_enabled           = true
	mat.emission                   = Color(0.5, 1.0, 1.0)
	mat.emission_energy_multiplier = 3.0
	mesh.set_surface_override_material(0, mat)
	var tween := create_tween()
	tween.tween_property(mat, "emission_energy_multiplier", 0.0, 0.08)
	tween.tween_callback(func(): mesh.set_surface_override_material(0, null))


func _find_mesh(node: Node) -> MeshInstance3D:
	if node is MeshInstance3D:
		return node as MeshInstance3D
	for child in node.get_children():
		var result := _find_mesh(child)
		if result:
			return result
	return null


func _on_died() -> void:
	_spawn_death_vfx()
	_spawn_bits()
	if _should_ragdoll():
		_enter_ragdoll()
	else:
		queue_free()


## Override to return false and skip ragdoll (e.g. volatile drone explodes instead).
func _should_ragdoll() -> bool:
	return true


func _enter_ragdoll() -> void:
	_dying = true
	remove_from_group("enemy")
	set_collision_layer_value(1, false)
	set_collision_mask_value(1, false)
	# Tip the mesh over while sliding to a stop
	var mesh := _find_mesh(self)
	if mesh:
		var tween := create_tween()
		tween.set_parallel(true)
		tween.tween_property(mesh, "scale:y", 0.05, 1.1).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
		tween.tween_property(mesh, "rotation_degrees:x", 90.0, 1.1).set_trans(Tween.TRANS_CUBIC)
	get_tree().create_timer(1.3).timeout.connect(queue_free)


## Override in subclasses to customise death VFX colour/size.
func _spawn_death_vfx() -> void:
	var burst := EnemyDeathBurst.new()
	get_parent().add_child(burst)
	burst.global_position = global_position
	burst.play()
	CameraShake.add_trauma(0.25)


func _spawn_bits() -> void:
	var count := randi_range(2, 3)
	for _i in count:
		var bit: BitPickup = Prefabs.bit_pickup_prefab.instantiate()
		get_parent().add_child(bit)
		bit.global_position = global_position + Vector3(0.0, 0.5, 0.0)
		bit.throw_random()
