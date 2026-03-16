extends RigidBody3D
class_name Pickup


func _ready() -> void:
	add_to_group("pickup")


func collect() -> void:
	_on_collected()
	queue_free()


func _on_collected() -> void:
	pass
