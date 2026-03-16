extends Node
class_name SaveManager

const SAVE_PATH    := "user://save.json"
const SAVE_VERSION := 1


static func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)


static func save() -> void:
	var data := {
		"version":  SAVE_VERSION,
		"wallet":   _pack_wallet(),
		"career":   _pack_career(),
	}
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if not file:
		push_error("SaveManager: could not open '%s' for writing" % SAVE_PATH)
		return
	file.store_string(JSON.stringify(data, "\t"))
	file.close()


## Returns true if a save file was found and loaded successfully.
static func load() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var file := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not file:
		return false
	var text   := file.get_as_text()
	file.close()
	var parsed: Variant = JSON.parse_string(text)
	if not parsed is Dictionary:
		push_error("SaveManager: save file is corrupt")
		return false
	_unpack(parsed)
	return true


static func delete_save() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(SAVE_PATH))


# ── Serialise ──────────────────────────────────────────────────────────────────

static func _pack_wallet() -> Dictionary:
	var keys: Array = []
	for item in PlayerWallet.purchased:
		keys.append(_item_to_key(item))
	return {
		"bits":      PlayerWallet.total_bits,
		"cycles":    PlayerWallet.total_cycles,
		"purchased": keys,
	}


static func _pack_career() -> Dictionary:
	return {
		"enemies_killed":     CareerStats.enemies_killed,
		"damage_dealt":       CareerStats.damage_dealt,
		"damage_taken":       CareerStats.damage_taken,
		"tower_damage_taken": CareerStats.tower_damage_taken,
		"time_played":        CareerStats.time_played,
		"runs_completed":     CareerStats.runs_completed,
		"waves_cleared":      CareerStats.waves_cleared,
		"best_wave":          CareerStats.best_wave,
		"bits_earned":        CareerStats.bits_earned,
		"cycles_earned":      CareerStats.cycles_earned,
		"towers_lost":        CareerStats.towers_lost,
	}


static func _item_to_key(item: UpgradeItem) -> String:
	for key in UpgradeRegistry.all_keys():
		if UpgradeRegistry.find(key) == item:
			return key
	push_warning("SaveManager: unknown UpgradeItem '%s'" % item.display_name)
	return ""


# ── Deserialise ────────────────────────────────────────────────────────────────

static func _unpack(data: Dictionary) -> void:
	UpgradeRegistry.build()
	if data.has("wallet"):
		_unpack_wallet(data["wallet"])
	if data.has("career"):
		_unpack_career(data["career"])


static func _unpack_wallet(d: Dictionary) -> void:
	PlayerWallet.total_bits   = d.get("bits",   0)
	PlayerWallet.total_cycles = d.get("cycles", 0.0)
	PlayerWallet.purchased.clear()
	for key in d.get("purchased", []):
		if key.is_empty():
			continue
		var item := UpgradeRegistry.find(key)
		if item:
			PlayerWallet.purchased.append(item)


static func _unpack_career(d: Dictionary) -> void:
	CareerStats.enemies_killed     = d.get("enemies_killed",     0)
	CareerStats.damage_dealt       = d.get("damage_dealt",       0)
	CareerStats.damage_taken       = d.get("damage_taken",       0)
	CareerStats.tower_damage_taken = d.get("tower_damage_taken", 0)
	CareerStats.time_played        = d.get("time_played",        0.0)
	CareerStats.runs_completed     = d.get("runs_completed",     0)
	CareerStats.waves_cleared      = d.get("waves_cleared",      0)
	CareerStats.best_wave          = d.get("best_wave",          0)
	CareerStats.bits_earned        = d.get("bits_earned",        0)
	CareerStats.cycles_earned      = d.get("cycles_earned",      0.0)
	CareerStats.towers_lost        = d.get("towers_lost",        0)
