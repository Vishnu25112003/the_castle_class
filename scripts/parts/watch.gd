class_name Watch
extends Node3D
## The broken watch. It ticks near the truth. A small ring of light shows every
## tick, for players who cannot hear it.

## Something sets this every moment: 0 is silent, and 1 is very near.
var strength := 0.0

var _ring := MeshInstance3D.new()
var _since := 0.0


func _ready() -> void:
	process_physics_priority = 20
	position = Vector3(0.0, 1.0, 0.45)
	var torus := TorusMesh.new()
	torus.inner_radius = 0.9
	torus.outer_radius = 1.0
	torus.rings = 24
	torus.ring_segments = 4
	_ring.mesh = torus
	_ring.rotation.x = PI * 0.5
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(1.0, 0.8, 0.4, 0.0)
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.no_depth_test = true
	_ring.material_override = material
	_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_ring.visible = false
	add_child(_ring)


func is_ticking() -> bool:
	return _ring.visible


func _physics_process(delta: float) -> void:
	_since += delta
	var pause := lerpf(1.1, 0.42, strength)
	if strength > 0.01 and _since >= pause:
		_since = 0.0
		Sounds.play(&"tick", lerpf(-16.0, 0.0, strength))
		_ring.visible = true
	if _ring.visible:
		var part := _since / 0.38
		_ring.visible = part < 1.0
		_ring.scale = Vector3.ONE * lerpf(0.12, 0.75, part)
		_ring.material_override.albedo_color.a = 0.85 * (1.0 - part) * (0.4 + 0.6 * strength)
	strength = 0.0  # Whoever wants ticking asks again next time.
