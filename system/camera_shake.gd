extends Node

@export var decay_speed: float   = 2.0
@export var max_offset:  Vector3 = Vector3(0.3, 0.3, 0.0)
@export var noise_speed: float   = 80.0

var trauma: float   = 0.0
var offset: Vector3 = Vector3.ZERO

var _noise_time: float = 0.0
var _noise: FastNoiseLite


func _ready() -> void:
	_noise = FastNoiseLite.new()
	_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX_SMOOTH


func add_trauma(amount: float) -> void:
	trauma = minf(trauma + amount, 1.0)


func _process(delta: float) -> void:
	if trauma <= 0.0:
		offset = Vector3.ZERO
		return
	trauma       = maxf(0.0, trauma - decay_speed * delta)
	_noise_time += delta * noise_speed
	var shake   := trauma * trauma
	offset = Vector3(
		_noise.get_noise_2d(_noise_time, 0.0)   * max_offset.x * shake,
		_noise.get_noise_2d(_noise_time, 100.0) * max_offset.y * shake,
		0.0
	)
