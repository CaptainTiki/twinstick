extends Node3D
class_name BulletImpact

## Spawn, set global_position, then call play().
func play() -> void:
	var p := GPUParticles3D.new()
	p.amount        = 10
	p.lifetime      = 0.2
	p.one_shot      = true
	p.explosiveness = 0.95

	var pmat := ParticleProcessMaterial.new()
	pmat.direction            = Vector3(0, 1, 0)
	pmat.spread               = 180.0
	pmat.initial_velocity_min = 3.0
	pmat.initial_velocity_max = 6.0
	pmat.gravity              = Vector3(0, -4.0, 0)
	pmat.scale_min            = 0.05
	pmat.scale_max            = 0.12
	p.process_material = pmat

	var sphere := SphereMesh.new()
	sphere.radius = 0.03
	sphere.height = 0.06
	var mmat := StandardMaterial3D.new()
	mmat.shading_mode            = BaseMaterial3D.SHADING_MODE_UNSHADED
	mmat.albedo_color            = Color(0.3, 1.0, 1.0)
	mmat.emission_enabled        = true
	mmat.emission                = Color(0.3, 1.0, 1.0)
	mmat.emission_energy_multiplier = 3.0
	sphere.surface_set_material(0, mmat)
	p.draw_pass_1 = sphere

	add_child(p)
	p.emitting = true

	get_tree().create_timer(p.lifetime + 0.1).timeout.connect(queue_free)
