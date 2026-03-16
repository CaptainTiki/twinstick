extends Node
class_name DamageableComponent

## Armor reduces incoming damage by a flat amount before forwarding to HealthComponent.
## Set to 0 for no reduction (default).
@export var armor: int = 0
@export var health_component: HealthComponent


func _ready() -> void:
	get_parent().add_to_group("damageable")


func take_damage(amount: int) -> void:
	print(get_parent().name)
	var modified : float = max(0, amount - armor)
	health_component.take_damage(modified)
