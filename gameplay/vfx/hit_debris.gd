extends Node3D
class_name HitDebris

## Spawns flying debris chunks scaled to damage fraction of max HP.
## Call play() after setting global_position.

const GRAVITY    := 10.0
const FLOOR_Y    := 0.04  # approximate world floor — chunks settle here

var _chunks: Array[Dictionary] = []


func play(damage_ratio: float, tint: Color = Color(0.28, 0.28, 0.32)) -> void:
	# Doubled: up to 14 chunks, minimum 2
	var count := clampi(int(ceil(damage_ratio * 14.0)), 2, 14)
	for _i in count:
		_spawn_chunk(tint)


func _spawn_chunk(tint: Color) -> void:
	var chunk := MeshInstance3D.new()
	var box   := BoxMesh.new()
	var s     := randf_range(0.06, 0.22)
	box.size  = Vector3(s, s * randf_range(0.3, 1.8), s * randf_range(0.3, 1.4))
	chunk.mesh = box
	var mat := StandardMaterial3D.new()
	mat.albedo_color = tint.darkened(randf_range(0.0, 0.35))
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	chunk.material_override = mat
	add_child(chunk)
	chunk.global_position = global_position + Vector3(
		randf_range(-0.4, 0.4), randf_range(0.2, 1.0), randf_range(-0.4, 0.4))
	# Longer lifetime so debris lingers on the battlefield
	var lifetime := randf_range(3.0, 6.0)
	_chunks.append({
		"node":     chunk,
		"vel":      Vector3(randf_range(-3.5, 3.5), randf_range(1.5, 4.5), randf_range(-3.5, 3.5)),
		"lifetime": lifetime,
		"elapsed":  0.0,
		"mat":      mat,
		"settled":  false,
	})


func _process(delta: float) -> void:
	var all_done := true
	for c in _chunks:
		if c["elapsed"] >= c["lifetime"]:
			continue
		all_done = false
		c["elapsed"] += delta
		var t: float = c["elapsed"] / c["lifetime"]

		if not c["settled"]:
			c["vel"].y -= GRAVITY * delta
			var node := c["node"] as Node3D
			node.global_position += (c["vel"] as Vector3) * delta
			# Land when at or below floor level
			if node.global_position.y <= FLOOR_Y and (c["vel"] as Vector3).y < 0.0:
				node.global_position.y = FLOOR_Y
				c["vel"] = Vector3.ZERO
				c["settled"] = true

		# Only begin fading in the last 25% of lifetime
		var fade_t := maxf(0.0, (t - 0.75) / 0.25)
		c["mat"].albedo_color.a = 1.0 - fade_t

	if all_done:
		queue_free()
