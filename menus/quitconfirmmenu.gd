extends Control


func _on_yes_btn_pressed() -> void:
	get_tree().quit()


func _on_no_btn_pressed() -> void:
	MenuManager.close_modal()
