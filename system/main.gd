extends Node3D
class_name Main

static var instance: Main

@onready var game_root: Node3D = $GameRoot

var current_level: Node3D = null


static func load_level(level: PackedScene) -> void:
	RunStats.reset()
	if instance.current_level:
		instance.current_level.queue_free()
	MenuManager.instance.hide_menus()
	instance.current_level = level.instantiate()
	instance.game_root.add_child(instance.current_level)
	instance._setup_hud.call_deferred()


static func unload_level() -> void:
	instance.get_tree().paused = false
	if instance.current_level:
		instance.current_level.queue_free()
		instance.current_level = null
	HUD.instance.hide()
	MenuManager.instance.show_menus()


func _setup_hud() -> void:
	var player  := get_tree().get_first_node_in_group("player")
	var tower   := get_tree().get_first_node_in_group("tower")
	var spawner := get_tree().get_first_node_in_group("wave_spawner")
	if player and tower and spawner:
		var player_hp := player.get_node("HealthComponent") as HealthComponent
		var tower_hp  := tower.get_node("HealthComponent")  as HealthComponent
		player_hp.damage_received.connect(func(amt): RunStats.damage_taken += amt)
		tower_hp.damage_received.connect(func(amt): RunStats.tower_damage_taken += amt)
		HUD.instance.setup(player_hp, tower_hp, spawner as WaveSpawner)
		HUD.instance.show()


func _ready() -> void:
	instance = self
	MenuManager.change_to_menu(Prefabs.titlescreenprefab)
