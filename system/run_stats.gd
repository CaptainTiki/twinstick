extends Node
class_name RunStats

static var end_reason:         String = ""
static var enemies_killed:     int    = 0
static var damage_dealt:       int    = 0
static var damage_taken:       int    = 0
static var tower_damage_taken: int    = 0
static var bits:          int   = 0
static var cycles:        float = 0.0
static var waves_reached: int   = 0

static var _start_time: float = 0.0


static func reset() -> void:
	end_reason         = ""
	enemies_killed     = 0
	damage_dealt       = 0
	damage_taken       = 0
	tower_damage_taken = 0
	bits               = 0
	cycles             = 0.0
	waves_reached      = 0
	_start_time        = Time.get_ticks_msec() / 1000.0


static func elapsed_seconds() -> float:
	return Time.get_ticks_msec() / 1000.0 - _start_time


static func format_elapsed() -> String:
	var secs := int(elapsed_seconds())
	return "%d:%02d" % [secs / 60, secs % 60]
