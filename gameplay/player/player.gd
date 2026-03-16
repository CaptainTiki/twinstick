extends CharacterBody3D
class_name Player

const BASE_MOVE_SPEED    := 6.0
const BASE_FIRE_COOLDOWN := 0.25
const BASE_BULLET_DAMAGE := 20
const GRAVITY            := 20.0
const GRENADE_COOLDOWN   := 5.0
const COLLECT_RADIUS     := 1.5   # instant-collect within this distance
const MAGNET_SPEED_MIN   := 5.0   # pull speed at the edge of magnet range
const MAGNET_SPEED_MAX   := 22.0  # pull speed when very close

@onready var visual_root:     Node3D = $VisualRoot
@onready var pickup_detector: Area3D = $PickupDetector

var _move_speed:      float
var _fire_cooldown:   float
var _bullet_damage:   int
var _fire_timer:      float = 0.0
var _grenade_timer:   float = 0.0
var _pickups_in_range: Array = []


func _ready() -> void:
	add_to_group("player")
	$HealthComponent.died.connect(_on_died)
	pickup_detector.body_entered.connect(_on_pickup_entered)
	pickup_detector.body_exited.connect(_on_pickup_exited)
	_apply_upgrades()


func _apply_upgrades() -> void:
	_move_speed    = BASE_MOVE_SPEED    + PlayerWallet.get_total_effect(UpgradeItem.Effect.PLAYER_MOVE_SPEED)
	_fire_cooldown = maxf(0.05, BASE_FIRE_COOLDOWN - PlayerWallet.get_total_effect(UpgradeItem.Effect.FIRE_RATE))
	_bullet_damage = BASE_BULLET_DAMAGE + int(PlayerWallet.get_total_effect(UpgradeItem.Effect.BULLET_DAMAGE))
	var hp_bonus := int(PlayerWallet.get_total_effect(UpgradeItem.Effect.PLAYER_MAX_HP))
	if hp_bonus > 0:
		$HealthComponent.max_hp     += hp_bonus
		$HealthComponent.current_hp  = $HealthComponent.max_hp


func _on_pickup_entered(body: Node3D) -> void:
	if body.is_in_group("pickup") and not _pickups_in_range.has(body):
		_pickups_in_range.append(body)


func _on_pickup_exited(body: Node3D) -> void:
	_pickups_in_range.erase(body)


func _on_died() -> void:
	Engine.time_scale = 1.0
	RunStats.end_reason = "GUARDIAN FALLEN"
	get_tree().paused = true
	MenuManager.show_modal(Prefabs.end_screen_prefab)


func _physics_process(delta: float) -> void:
	_apply_gravity(delta)
	_handle_movement()
	_handle_aim()
	_handle_fire(delta)
	_handle_magnet()
	move_and_slide()


func _apply_gravity(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= GRAVITY * delta


func _handle_movement() -> void:
	var input_dir := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	velocity.x = input_dir.x * _move_speed
	velocity.z = input_dir.y * _move_speed


func _handle_aim() -> void:
	# Controller right stick takes priority over mouse
	var stick := Input.get_vector("aim_left", "aim_right", "aim_up", "aim_down")
	if stick.length_squared() > 0.25:
		_face_direction(Vector3(stick.x, 0.0, stick.y))
		return

	# Mouse: ray from camera intersected with the ground plane at player Y
	var camera := get_viewport().get_camera_3d()
	if not camera:
		return
	var ray_origin := camera.project_ray_origin(get_viewport().get_mouse_position())
	var ray_dir    := camera.project_ray_normal(get_viewport().get_mouse_position())
	if is_zero_approx(ray_dir.y):
		return
	var t         := (global_position.y - ray_origin.y) / ray_dir.y
	var world_pos := ray_origin + ray_dir * t
	var aim_dir   := (world_pos - global_position)
	aim_dir.y = 0.0
	if aim_dir.length_squared() > 0.01:
		_face_direction(aim_dir.normalized())


func _handle_fire(delta: float) -> void:
	_fire_timer    -= delta
	_grenade_timer -= delta
	if Input.is_action_pressed("fire") and _fire_timer <= 0.0:
		_fire_timer = _fire_cooldown
		_spawn_bullet()
	if Input.is_action_just_pressed("fire_alt") and _grenade_timer <= 0.0:
		_grenade_timer = GRENADE_COOLDOWN
		_throw_grenade()


func _handle_magnet() -> void:
	var magnet_radius : float = (pickup_detector.get_node("CollisionShape3D") as CollisionShape3D ).shape.radius
	var to_collect: Array = []
	for pickup in _pickups_in_range:
		if not is_instance_valid(pickup):
			continue
		var to_player : Vector3 = global_position - pickup.global_position
		to_player.y   = 0.0
		var dist      := to_player.length()
		if dist < COLLECT_RADIUS:
			to_collect.append(pickup)
			continue
		# Scale pull speed: faster as it gets closer
		var t          := 1.0 - dist / magnet_radius
		var pull_speed := lerpf(MAGNET_SPEED_MIN, MAGNET_SPEED_MAX, t * t)
		pickup.linear_velocity = to_player.normalized() * pull_speed
	for pickup in to_collect:
		_pickups_in_range.erase(pickup)
		pickup.collect()


func _spawn_bullet() -> void:
	var bullet: Area3D = Prefabs.pulse_bullet_prefab.instantiate()
	var aim_dir  := -visual_root.global_basis.z
	var muzzle   := global_position + Vector3(0.0, 0.9, 0.0) + aim_dir * 0.7
	bullet.damage = _bullet_damage
	get_parent().add_child.call_deferred(bullet)
	bullet.global_position = muzzle
	bullet.direction       = aim_dir
	CameraShake.add_trauma(0.08)
	var flash := MuzzleFlash.new()
	get_parent().add_child(flash)
	flash.global_position = muzzle + aim_dir * 0.1
	flash.play()


func _throw_grenade() -> void:
	var aim_dir := -visual_root.global_basis.z
	var grenade: Node3D = Prefabs.grenade_prefab.instantiate()
	get_parent().add_child(grenade)
	grenade.global_position = global_position + Vector3(0.0, 1.0, 0.0) + aim_dir * 0.8
	grenade.throw(aim_dir)
	CameraShake.add_trauma(0.06)


func _face_direction(direction: Vector3) -> void:
	visual_root.look_at(visual_root.global_position + direction, Vector3.UP)
