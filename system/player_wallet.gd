extends Node
class_name PlayerWallet

static var total_bits:   int   = 0
static var total_cycles: float = 0.0
static var purchased:    Array[UpgradeItem] = []


static func add_run_earnings() -> void:
	total_bits   += RunStats.bits
	total_cycles += RunStats.cycles


static func is_purchased(item: UpgradeItem) -> bool:
	return purchased.has(item)


static func can_afford(item: UpgradeItem) -> bool:
	return total_bits >= item.cost_bits and int(total_cycles) >= item.cost_cycles


static func purchase_count(item: UpgradeItem) -> int:
	var count := 0
	for p in purchased:
		if p == item:
			count += 1
	return count


static func purchase(item: UpgradeItem) -> bool:
	if not can_afford(item):
		return false
	total_bits   -= item.cost_bits
	total_cycles -= item.cost_cycles
	purchased.append(item)
	return true


static func reset() -> void:
	total_bits   = 0
	total_cycles = 0.0
	purchased.clear()


static func get_total_effect(effect: UpgradeItem.Effect) -> float:
	var total := 0.0
	for item in purchased:
		if item.effect == effect:
			total += item.effect_value
	return total
