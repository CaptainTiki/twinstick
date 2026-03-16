extends Node3D

const CAMERA_OFFSET  := Vector3(0.0, 14.0, 10.0)
const FOLLOW_SPEED   := 8.0

@onready var camera_3d: Camera3D = $Camera3D

var target: Node3D = null


func _ready() -> void:
	camera_3d.position = CAMERA_OFFSET
	camera_3d.look_at(global_position, Vector3.UP)
	target = get_tree().get_first_node_in_group("player")


func _process(delta: float) -> void:
	if not target:
		return
	var desired := Vector3(target.global_position.x, 0.0, target.global_position.z)
	global_position    = global_position.lerp(desired, FOLLOW_SPEED * delta)
	camera_3d.position = CAMERA_OFFSET + CameraShake.offset
