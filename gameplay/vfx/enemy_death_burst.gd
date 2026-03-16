extends Node3D
class_name EnemyDeathBurst

var particle_count: int   = 20
var burst_radius:   float = 0.8
var lifetime:       float = 0.4
var tint:           Color = Color(0.3, 0.9, 0.3)

## Spawn, set global_position and any vars, then call play().
func play() -> void:
	var p := GPUParticles3D.new()
	p.amount        = particle_count
	p.lifetime      = lifetime
	p.one_shot      = true
	p.explosiveness = 0.95

	var pmat := ParticleProcessMaterial.new()
	pmat.direction            = Vector3(0, 1, 0)
	pmat.spread               = 180.0
	pmat.initial_velocity_min = burst_radius * 2.5
	pmat.initial_velocity_max = burst_radius * 5.0
	pmat.gravity              = Vector3(0, -3.0, 0)
	pmat.scale_min            = 0.07
	pmat.scale_max            = 0.22
	p.process_material = pmat

	var sphere := SphereMesh.new()
	sphere.radius = 0.05
	sphere.height = 0.10
	var mmat := StandardMaterial3D.new()
	mmat.shading_mode            = BaseMaterial3D.SHADING_MODE_UNSHADED
	mmat.albedo_color            = tint
	mmat.emission_enabled        = true
	mmat.emission                = tint
	mmat.emission_energy_multiplier = 2.5
	sphere.surface_set_material(0, mmat)
	p.draw_pass_1 = sphere

	add_child(p)
	p.emitting = true

	var ring := ShockwaveRing.new()
	add_child(ring)
	ring.play(2.0, tint, 0.35)

	get_tree().create_timer(lifetime + 0.4).timeout.connect(queue_free)
