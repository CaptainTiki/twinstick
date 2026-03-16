extends Node3D
class_name ShockwaveRing

## Spawn, set global_position, then call play().
func play(max_scale: float, color: Color, duration: float = 0.4) -> void:
	var cyl := CylinderMesh.new()
	cyl.top_radius      = 0.5
	cyl.bottom_radius   = 0.5
	cyl.height          = 0.06
	cyl.radial_segments = 24

	var mat := StandardMaterial3D.new()
	mat.shading_mode            = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency            = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color            = Color(color.r, color.g, color.b, 0.9)
	mat.emission_enabled        = true
	mat.emission                = color
	mat.emission_energy_multiplier = 2.0
	mat.cull_mode               = BaseMaterial3D.CULL_DISABLED
	cyl.surface_set_material(0, mat)

	var ring := MeshInstance3D.new()
	ring.mesh  = cyl
	ring.scale = Vector3.ZERO
	add_child(ring)

	var tween := create_tween().set_parallel(true)
	tween.tween_property(ring, "scale",         Vector3(max_scale, 1.0, max_scale),           duration)
	tween.tween_property(mat,  "albedo_color",  Color(color.r, color.g, color.b, 0.0), duration)

	get_tree().create_timer(duration + 0.1).timeout.connect(queue_free)
