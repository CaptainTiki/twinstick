extends Control
class_name HUD

static var instance: HUD

@onready var player_hp_label:  Label     = $MarginContainer/VBoxContainer/PlayerHPLabel
@onready var tower_hp_label:   Label     = $MarginContainer/VBoxContainer/TowerHPLabel
@onready var enemies_label:    Label     = $MarginContainer/VBoxContainer/EnemiesLabel
@onready var bits_label:       Label     = $MarginContainer/VBoxContainer/BitsLabel
@onready var cycles_label:     Label     = $MarginContainer/VBoxContainer/CyclesLabel
@onready var wave_label:       Label     = $WaveMargin/WaveLabel
@onready var countdown_label:  Label     = $CountdownLabel
@onready var damage_vignette:  ColorRect = $DamageVignette
@onready var wave_flash:       ColorRect = $WaveFlash

var _spawner: WaveSpawner = null


func _ready() -> void:
	instance = self


func setup(player_health: HealthComponent, tower_health: HealthComponent, spawner: WaveSpawner) -> void:
	_spawner = spawner
	player_health.health_changed.connect(_on_player_health_changed)
	tower_health.health_changed.connect(_on_tower_health_changed)
	spawner.enemy_count_changed.connect(_on_enemy_count_changed)
	spawner.wave_started.connect(_on_wave_started)
	spawner.wave_cleared.connect(_on_wave_cleared)
	_on_player_health_changed(player_health.current_hp, player_health.max_hp)
	_on_tower_health_changed(tower_health.current_hp, tower_health.max_hp)
	_on_enemy_count_changed(spawner.get_active_enemy_count())
	_on_wave_started(0)


func _process(_delta: float) -> void:
	if _spawner and countdown_label.visible:
		countdown_label.text = "NEXT WAVE  %.1f" % _spawner.get_between_wave_time_left()
	bits_label.text   = "BITS     %d"   % RunStats.bits
	cycles_label.text = "CYCLES   %.0f" % RunStats.cycles


func show_damage_vignette() -> void:
	damage_vignette.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(damage_vignette, "modulate:a", 0.35, 0.10)
	tween.tween_property(damage_vignette, "modulate:a", 0.0,  0.30)


func _on_wave_started(wave_number: int) -> void:
	wave_label.text         = "WAVE  %d" % (wave_number + 1)
	countdown_label.visible = false


func _on_wave_cleared(wave_number: int) -> void:
	RunStats.waves_reached = wave_number + 1
	countdown_label.visible = true
	_wave_clear_effects()


func _wave_clear_effects() -> void:
	CameraShake.add_trauma(0.3)
	# Slow-motion dip — timer runs in real time so it ignores the scale change
	Engine.time_scale = 0.6
	get_tree().create_timer(0.4, true, false, true).timeout.connect(
		func(): Engine.time_scale = 1.0
	)
	# White flash
	wave_flash.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(wave_flash, "modulate:a", 0.15, 0.10)
	tween.tween_property(wave_flash, "modulate:a", 0.0,  0.20)


func _on_player_health_changed(current: int, maximum: int) -> void:
	player_hp_label.text = "PLAYER   %d / %d" % [current, maximum]


func _on_tower_health_changed(current: int, maximum: int) -> void:
	tower_hp_label.text  = "TOWER    %d / %d" % [current, maximum]


func _on_enemy_count_changed(count: int) -> void:
	enemies_label.text   = "ENEMIES  %d" % count
