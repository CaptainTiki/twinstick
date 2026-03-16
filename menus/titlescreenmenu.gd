extends Control


func _ready() -> void:
	$AutoCloseTimer.start()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_pressed():
		MenuManager.change_to_menu(Prefabs.mainmenuprefab)


func _on_auto_close_timer_timeout() -> void:
	# TODO: replace auto-close with proper "press any key" detection or intro sequence
	MenuManager.change_to_menu(Prefabs.mainmenuprefab)
