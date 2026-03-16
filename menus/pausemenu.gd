extends Control


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("pause"):
		_resume()


func _resume() -> void:
	get_tree().paused = false
	MenuManager.close_modal()


func _on_resume_btn_pressed() -> void:
	_resume()


func _on_exit_btn_pressed() -> void:
	Main.unload_level()
	MenuManager.close_modal()


func _on_super_quit_btn_pressed() -> void:
	get_tree().quit()
