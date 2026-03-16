extends StaticBody3D
class_name Tower

@export var cycles_per_second: float = 2.0


func _ready() -> void:
	add_to_group("tower")
	$HealthComponent.died.connect(_on_died)
	$HealthComponent.damage_received.connect(_on_damage_received)
	var hp_bonus := int(PlayerWallet.get_total_effect(UpgradeItem.Effect.TOWER_MAX_HP))
	if hp_bonus > 0:
		$HealthComponent.max_hp += hp_bonus
		$HealthComponent.current_hp = $HealthComponent.max_hp
	cycles_per_second += PlayerWallet.get_total_effect(UpgradeItem.Effect.TOWER_CYCLES_RATE)


func _process(delta: float) -> void:
	RunStats.cycles += cycles_per_second * delta


func _on_damage_received(_amount) -> void:
	CameraShake.add_trauma(0.55)
	if HUD.instance:
		HUD.instance.show_damage_vignette()
	var ring := ShockwaveRing.new()
	get_parent().add_child(ring)
	ring.global_position = global_position
	ring.play(4.0, Color(1.0, 0.3, 0.1), 0.5)


func _on_died() -> void:
	Engine.time_scale = 1.0
	RunStats.end_reason = "TOWER DESTROYED"
	get_tree().paused = true
	MenuManager.show_modal(Prefabs.end_screen_prefab)
