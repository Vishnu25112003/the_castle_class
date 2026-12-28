class_name Torch
extends Node3D
## Aran's weak old torch. It lights only three steps around him, never runs
## out, and sometimes shakes and goes off for a moment.

const ENERGY := 1.5
const RANGE := 3.4

@export var is_on := true
@export var flickers := true

var light := OmniLight3D.new()

var _next_flicker := 14.0
var _flicker_left := 0.0


func _ready() -> void:
	light.light_color = Color(1.0, 0.84, 0.6)
	light.omni_range = RANGE
	light.omni_attenuation = 1.2
	light.shadow_enabled = true
	light.light_cull_mask = 0xFFFFF & ~PlayerModel.LAYER  # Too close: it would burn his shirt white.
	add_child(light)


func _process(delta: float) -> void:
	if _flicker_left > 0.0:
		_flicker_left -= delta
	elif flickers and is_on:
		_next_flicker -= delta
		if _next_flicker <= 0.0:
			_flicker_left = randf_range(0.35, 0.7)
			_next_flicker = randf_range(14.0, 32.0)
	var strength := 1.0
	if _flicker_left > 0.0:
		strength = 0.0 if _flicker_left < 0.25 else (0.35 + 0.65 * absf(sin(_flicker_left * 45.0)))
	light.visible = is_on and strength > 0.0
	light.light_energy = ENERGY * strength
