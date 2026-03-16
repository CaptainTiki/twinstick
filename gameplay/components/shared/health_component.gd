extends Node
class_name HealthComponent

@export var max_hp: int = 100

var current_hp: int

signal health_changed(current: int, maximum: int)
signal damage_received(amount: int)
signal died


func _ready() -> void:
	current_hp = max_hp


func take_damage(amount: int) -> void:
	if current_hp <= 0:
		return
	var actual : float = min(current_hp, amount)
	current_hp = max(0, current_hp - amount)
	health_changed.emit(current_hp, max_hp)
	damage_received.emit(actual)
	if current_hp == 0:
		died.emit()


func heal(amount: int) -> void:
	current_hp = min(max_hp, current_hp + amount)
	health_changed.emit(current_hp, max_hp)


## Kills without going through take_damage — skips damage_received signal.
## Use when the entity destroys itself (e.g. volatile explosion) so that
## any listeners on died (wave spawner, etc.) still fire correctly.
func force_kill() -> void:
	if current_hp <= 0:
		return
	current_hp = 0
	health_changed.emit(current_hp, max_hp)
	died.emit()
