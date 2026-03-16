extends Control


@onready var reason_label:    Label  = $Panel/Margin/VBox/ReasonLabel
@onready var time_label:      Label  = $Panel/Margin/VBox/TimeLabel
@onready var kills_label:     Label  = $Panel/Margin/VBox/KillsLabel
@onready var dmg_dealt_label: Label  = $Panel/Margin/VBox/DmgDealtLabel
@onready var dmg_taken_label: Label  = $Panel/Margin/VBox/DmgTakenLabel
@onready var tower_dmg_label: Label  = $Panel/Margin/VBox/TowerDmgLabel
@onready var ok_button:       Button = $Panel/Margin/VBox/OKButton


func _ready() -> void:
	reason_label.text    = RunStats.end_reason
	time_label.text      = "Time              %s"  % RunStats.format_elapsed()
	kills_label.text     = "Enemies Killed    %d"  % RunStats.enemies_killed
	dmg_dealt_label.text = "Damage Dealt      %d"  % RunStats.damage_dealt
	dmg_taken_label.text = "Damage Taken      %d"  % RunStats.damage_taken
	tower_dmg_label.text = "Tower Damage      %d"  % RunStats.tower_damage_taken
	ok_button.grab_focus()
	ok_button.pressed.connect(_on_ok_pressed)


func _on_ok_pressed() -> void:
	CareerStats.add_from_run()
	PlayerWallet.add_run_earnings()
	SaveManager.save()
	RunStats.reset()
	MenuManager.close_modal()
	Main.unload_level()
	MenuManager.change_to_menu(Prefabs.research_menu_prefab)
