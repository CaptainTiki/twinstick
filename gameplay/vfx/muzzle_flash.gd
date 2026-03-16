extends Node3D
class_name MuzzleFlash

## Spawn, set global_position, then call play().
func play() -> void:
	var light := OmniLight3D.new()
	light.light_color  = Color(1.0, 0.95, 0.8)
	light.light_energy = 3.0
	light.omni_range   = 3.0
	add_child(light)

	var tween := create_tween()
	tween.tween_property(light, "light_energy", 0.0, 0.06)
	tween.tween_callback(queue_free)
