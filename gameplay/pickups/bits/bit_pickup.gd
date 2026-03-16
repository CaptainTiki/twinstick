extends Pickup
class_name BitPickup


func throw_random() -> void:
	linear_velocity = Vector3(
		randf_range(-2.0, 2.0),
		randf_range(3.0, 6.0),
		randf_range(-2.0, 2.0)
	)


func _on_collected() -> void:
	RunStats.bits += 1
