extends Node
class_name CareerStats

static var enemies_killed:     int   = 0
static var damage_dealt:       int   = 0
static var damage_taken:       int   = 0
static var tower_damage_taken: int   = 0
static var time_played:        float = 0.0  # seconds
static var runs_completed:     int   = 0
static var waves_cleared:      int   = 0
static var best_wave:          int   = 0
static var bits_earned:        int   = 0
static var cycles_earned:      float = 0.0
static var towers_lost:        int   = 0


## Call once per completed run, before resetting RunStats.
static func add_from_run() -> void:
	enemies_killed     += RunStats.enemies_killed
	damage_dealt       += RunStats.damage_dealt
	damage_taken       += RunStats.damage_taken
	tower_damage_taken += RunStats.tower_damage_taken
	time_played        += RunStats.elapsed_seconds()
	runs_completed     += 1
	waves_cleared      += RunStats.waves_reached
	best_wave           = maxi(best_wave, RunStats.waves_reached)
	bits_earned        += RunStats.bits
	cycles_earned      += RunStats.cycles
	if RunStats.end_reason == "TOWER DESTROYED":
		towers_lost += 1


static func reset() -> void:
	enemies_killed     = 0
	damage_dealt       = 0
	damage_taken       = 0
	tower_damage_taken = 0
	time_played        = 0.0
	runs_completed     = 0
	waves_cleared      = 0
	best_wave          = 0
	bits_earned        = 0
	cycles_earned      = 0.0
	towers_lost        = 0


static func format_time(seconds: float) -> String:
	var total := int(seconds)
	var hours := total / 3600
	var mins  := (total % 3600) / 60
	var secs  := total % 60
	if hours > 0:
		return "%dh %dm %ds" % [hours, mins, secs]
	return "%dm %ds" % [mins, secs]
