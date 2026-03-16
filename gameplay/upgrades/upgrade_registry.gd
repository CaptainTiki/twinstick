extends Node
class_name UpgradeRegistry

static var _built: bool = false

# Root
static var core: UpgradeItem

# Branch 1 — weapons
static var overclocked_barrel: UpgradeItem
static var explosive_rounds:   UpgradeItem
static var depleted_cores:     UpgradeItem

# Branch 2 — guardian
static var reinforced_frame:   UpgradeItem
static var combat_stims:       UpgradeItem
static var tactical_sprint:    UpgradeItem

# Branch 3 — tower defence
static var hardened_tower:     UpgradeItem
static var fortified_walls:    UpgradeItem

# Branch 4 — cycles
static var efficient_synthesis: UpgradeItem
static var power_conduit:       UpgradeItem


static func build() -> void:
	if _built:
		return
	_built = true

	core               = _make("Signal Zero",        "Core systems online.",     0,  0,  UpgradeItem.Effect.NONE,                 0.0)

	overclocked_barrel = _make("Overclocked Barrel", "Reduce fire cooldown.",    8,  0,  UpgradeItem.Effect.FIRE_RATE,            0.05)
	overclocked_barrel.max_purchases = 3
	explosive_rounds   = _make("Explosive Rounds",   "+10 bullet damage.",       15, 0,  UpgradeItem.Effect.BULLET_DAMAGE,        10.0)
	depleted_cores     = _make("Depleted Cores",     "+20 bullet damage.",       20, 0,  UpgradeItem.Effect.BULLET_DAMAGE,        20.0)

	reinforced_frame   = _make("Reinforced Frame",   "+25 player max HP.",       10, 0,  UpgradeItem.Effect.PLAYER_MAX_HP,        25.0)
	combat_stims       = _make("Combat Stims",       "+1.0 move speed.",         12, 0,  UpgradeItem.Effect.PLAYER_MOVE_SPEED,    1.0)
	tactical_sprint    = _make("Tactical Sprint",    "+1.5 move speed.",         20, 0,  UpgradeItem.Effect.PLAYER_MOVE_SPEED,    1.5)

	hardened_tower     = _make("Hardened Tower",     "+50 tower max HP.",        0,  15, UpgradeItem.Effect.TOWER_MAX_HP,         50.0)
	fortified_walls    = _make("Fortified Walls",    "+75 tower max HP.",        0,  25, UpgradeItem.Effect.TOWER_MAX_HP,         75.0)

	efficient_synthesis = _make("Efficient Synthesis", "+0.5 cycles/sec.",       0,  10, UpgradeItem.Effect.TOWER_CYCLES_RATE,    0.5)
	power_conduit       = _make("Power Conduit",       "+1.0 cycles/sec.",       5,  20, UpgradeItem.Effect.TOWER_CYCLES_RATE,    1.0)


static func all_keys() -> Array[String]:
	return [
		"core",
		"overclocked_barrel",
		"explosive_rounds",
		"depleted_cores",
		"reinforced_frame",
		"combat_stims",
		"tactical_sprint",
		"hardened_tower",
		"fortified_walls",
		"efficient_synthesis",
		"power_conduit",
	]


static func find(key: String) -> UpgradeItem:
	match key:
		"core":                return core
		"overclocked_barrel":  return overclocked_barrel
		"explosive_rounds":    return explosive_rounds
		"depleted_cores":      return depleted_cores
		"reinforced_frame":    return reinforced_frame
		"combat_stims":        return combat_stims
		"tactical_sprint":     return tactical_sprint
		"hardened_tower":      return hardened_tower
		"fortified_walls":     return fortified_walls
		"efficient_synthesis": return efficient_synthesis
		"power_conduit":       return power_conduit
	push_warning("UpgradeRegistry.find: unknown key '%s'" % key)
	return null


static func _make(dname: String, desc: String, bits: int, cycles: int,
		eff: UpgradeItem.Effect, val: float) -> UpgradeItem:
	var item          := UpgradeItem.new()
	item.display_name  = dname
	item.description   = desc
	item.cost_bits     = bits
	item.cost_cycles   = cycles
	item.effect        = eff
	item.effect_value  = val
	return item
