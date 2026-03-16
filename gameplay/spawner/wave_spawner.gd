extends Node3D
class_name WaveSpawner

signal enemy_count_changed(count: int)
signal wave_started(wave_number: int)
signal wave_cleared(wave_number: int)

@export var enemy_entries: Array[EnemyEntry] = []
@export var budget_start: float = 5.0
## Each wave's budget = budget_start * budget_scale_per_wave^wave_number (exponential).
@export var budget_scale_per_wave: float = 1.45
@export var between_wave_wait: float = 2.0

@onready var spawn_path: Path3D = $SpawnPath
@onready var between_wave_timer: Timer = $BetweenWaveTimer

var _current_wave: int = 0
var _current_budget: float = 0.0
var _active_enemy_count: int = 0
var _wave_in_progress: bool = false


func _ready() -> void:
	add_to_group("wave_spawner")
	between_wave_timer.wait_time = between_wave_wait
	between_wave_timer.one_shot = true
	between_wave_timer.timeout.connect(_start_next_wave)
	_begin_first_wave()


func _begin_first_wave() -> void:
	_current_budget = budget_start * pow(budget_scale_per_wave, _current_wave)
	_start_wave()


func _start_next_wave() -> void:
	_current_wave += 1
	_current_budget = budget_start * pow(budget_scale_per_wave, _current_wave)
	_start_wave()


func _start_wave() -> void:
	_wave_in_progress = true
	wave_started.emit(_current_wave)
	var spawn_list := _build_spawn_list(_current_budget)
	for entry in spawn_list:
		_spawn_enemy(entry)


func _build_spawn_list(budget: float) -> Array[EnemyEntry]:
	var result: Array[EnemyEntry] = []
	var remaining := budget
	var max_iterations := 200
	var iteration := 0

	while remaining > 0.0 and iteration < max_iterations:
		iteration += 1
		var affordable := enemy_entries.filter(func(e): return e.cost <= remaining)
		if affordable.is_empty():
			break
		var chosen := _weighted_random(affordable)
		result.append(chosen)
		remaining -= chosen.cost

	return result


func _weighted_random(entries: Array) -> EnemyEntry:
	var total_weight := 0.0
	for e in entries:
		total_weight += e.weight
	var roll := randf() * total_weight
	var cumulative := 0.0
	for e in entries:
		cumulative += e.weight
		if roll <= cumulative:
			return e
	return entries[-1]


func _spawn_enemy(entry: EnemyEntry) -> void:
	var enemy: Node3D = entry.scene.instantiate()
	get_parent().add_child.call_deferred(enemy)
	enemy.global_position = _sample_spawn_position()
	_active_enemy_count += 1
	enemy_count_changed.emit(_active_enemy_count)
	var health: HealthComponent = enemy.get_node("HealthComponent")
	health.died.connect(_on_enemy_died)


func _sample_spawn_position() -> Vector3:
	var curve := spawn_path.curve
	if curve == null or curve.get_baked_length() == 0.0:
		return _default_circle_position()
	var t := randf()
	var local_pos := curve.sample_baked(t * curve.get_baked_length())
	return spawn_path.global_transform * local_pos


func _default_circle_position() -> Vector3:
	var angle := randf() * TAU
	var radius := 12.0
	return global_position + Vector3(cos(angle) * radius, 0.5, sin(angle) * radius)


func _on_enemy_died() -> void:
	_active_enemy_count -= 1
	RunStats.enemies_killed += 1
	enemy_count_changed.emit(_active_enemy_count)
	if _active_enemy_count <= 0 and _wave_in_progress:
		_wave_in_progress = false
		wave_cleared.emit(_current_wave)
		between_wave_timer.wait_time = between_wave_wait
		between_wave_timer.start()


func get_active_enemy_count() -> int:
	return _active_enemy_count


func get_between_wave_time_left() -> float:
	return between_wave_timer.time_left
