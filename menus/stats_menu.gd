extends Control

@onready var runs_label:       Label = $Panel/Margin/VBox/RunsLabel
@onready var time_label:       Label = $Panel/Margin/VBox/TimeLabel
@onready var best_wave_label:  Label = $Panel/Margin/VBox/BestWaveLabel
@onready var waves_label:      Label = $Panel/Margin/VBox/WavesLabel
@onready var kills_label:      Label = $Panel/Margin/VBox/KillsLabel
@onready var dmg_dealt_label:  Label = $Panel/Margin/VBox/DmgDealtLabel
@onready var dmg_taken_label:  Label = $Panel/Margin/VBox/DmgTakenLabel
@onready var tower_dmg_label:  Label = $Panel/Margin/VBox/TowerDmgLabel
@onready var towers_lost_label: Label = $Panel/Margin/VBox/TowersLostLabel
@onready var bits_label:       Label = $Panel/Margin/VBox/BitsLabel
@onready var cycles_label:     Label = $Panel/Margin/VBox/CyclesLabel


func _ready() -> void:
	runs_label.text        = "Runs Completed     %d"   % CareerStats.runs_completed
	time_label.text        = "Time Played        %s"   % CareerStats.format_time(CareerStats.time_played)
	best_wave_label.text   = "Best Wave          %d"   % CareerStats.best_wave
	waves_label.text       = "Waves Cleared      %d"   % CareerStats.waves_cleared
	kills_label.text       = "Enemies Killed     %d"   % CareerStats.enemies_killed
	dmg_dealt_label.text   = "Damage Dealt       %d"   % CareerStats.damage_dealt
	dmg_taken_label.text   = "Damage Taken       %d"   % CareerStats.damage_taken
	tower_dmg_label.text   = "Tower Damage       %d"   % CareerStats.tower_damage_taken
	towers_lost_label.text = "Towers Lost        %d"   % CareerStats.towers_lost
	bits_label.text        = "Bits Earned        %d"   % CareerStats.bits_earned
	cycles_label.text      = "Cycles Earned      %.0f" % CareerStats.cycles_earned


func _on_back_pressed() -> void:
	MenuManager.change_to_menu(Prefabs.research_menu_prefab)
