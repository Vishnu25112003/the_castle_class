class_name RoomAir
extends Node3D
## Slow dust around Aran, seen only where a light falls on it, and dark corners
## around the whole picture.

const DUST := 70

var _dust := CPUParticles3D.new()


func _ready() -> void:
	var quad := QuadMesh.new()
	quad.size = Vector2(0.035, 0.035)
	var look := StandardMaterial3D.new()
	look.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	look.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	look.albedo_color = Color(1, 1, 1, 0.55)
	look.albedo_texture = _soft_dot()
	look.roughness = 1.0
	quad.material = look
	_dust.mesh = quad
	_dust.amount = DUST
	_dust.lifetime = 9.0
	_dust.preprocess = 9.0
	_dust.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_dust.emission_box_extents = Vector3(9.0, 4.0, 2.6)
	_dust.gravity = Vector3.ZERO
	_dust.direction = Vector3(1, 0.3, 0)
	_dust.spread = 180.0
	_dust.initial_velocity_min = 0.03
	_dust.initial_velocity_max = 0.16
	var fade := Gradient.new()
	fade.set_color(0, Color(1, 1, 1, 0))
	fade.set_color(1, Color(1, 1, 1, 0))
	fade.add_point(0.25, Color.WHITE)
	fade.add_point(0.75, Color.WHITE)
	_dust.color_ramp = fade
	look.vertex_color_use_as_albedo = true
	_dust.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_dust)

	var layer := CanvasLayer.new()
	layer.layer = 1
	var corners := ColorRect.new()
	var material := ShaderMaterial.new()
	material.shader = preload("res://shaders/dark_corners.gdshader")
	corners.material = material
	corners.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(corners)
	corners.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(layer)


func _process(_delta: float) -> void:
	if Game.chapter:
		_dust.global_position = Game.chapter.player.global_position + Vector3(0, 3.0, 0.2)


static func _soft_dot() -> GradientTexture2D:
	var dot := GradientTexture2D.new()
	dot.width = 32
	dot.height = 32
	dot.fill = GradientTexture2D.FILL_RADIAL
	dot.fill_from = Vector2(0.5, 0.5)
	dot.fill_to = Vector2(1.0, 0.5)
	dot.gradient = Gradient.new()
	dot.gradient.set_color(0, Color.WHITE)
	dot.gradient.set_color(1, Color(1, 1, 1, 0))
	return dot
