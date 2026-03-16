extends Node3D


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		get_tree().paused = true
		MenuManager.show_modal(Prefabs.pausemenuprefab)
