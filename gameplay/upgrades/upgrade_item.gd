extends Resource
class_name UpgradeItem

enum Effect {
	NONE,
	PLAYER_MOVE_SPEED,
	PLAYER_MAX_HP,
	BULLET_DAMAGE,
	FIRE_RATE,          # reduces fire cooldown (seconds)
	TOWER_MAX_HP,
	TOWER_CYCLES_RATE,
}

@export var display_name: String = "Upgrade"
@export var description:  String = ""
@export var cost_bits:    int    = 0
@export var cost_cycles:  int    = 0
@export var effect:        Effect = Effect.NONE
@export var effect_value:  float  = 0.0
@export var max_purchases: int    = 1
