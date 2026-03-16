extends Control

@onready var continue_btn:    Button        = $HBoxContainer/VBoxContainer/ContinueBtn
@onready var confirm_panel:   PanelContainer = $NewGameConfirm


func _ready() -> void:
	continue_btn.visible = SaveManager.has_save()


func _on_continue_btn_pressed() -> void:
	SaveManager.load()
	MenuManager.change_to_menu(Prefabs.research_menu_prefab)


func _on_new_game_btn_pressed() -> void:
	if SaveManager.has_save():
		confirm_panel.visible = true
	else:
		_start_fresh()


func _on_confirm_pressed() -> void:
	confirm_panel.visible = false
	SaveManager.delete_save()
	_start_fresh()


func _on_cancel_pressed() -> void:
	confirm_panel.visible = false


func _start_fresh() -> void:
	PlayerWallet.reset()
	CareerStats.reset()
	RunStats.reset()
	MenuManager.change_to_menu(Prefabs.research_menu_prefab)


func _on_settings_btn_pressed() -> void:
	MenuManager.change_to_menu(Prefabs.settingsmenuprefab)


func _on_exit_btn_pressed() -> void:
	MenuManager.show_modal(Prefabs.quitconfirmmenuprefab)
