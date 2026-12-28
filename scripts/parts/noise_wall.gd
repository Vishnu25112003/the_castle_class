class_name NoiseWall
extends StaticBody3D
## A wall of TV noise. Nobody can walk through it.

@export var size := Vector3(0.5, 7.0, 5.0)
@export var closed := true:
	set(value):
		closed = value
		visible = value
		collision_layer = Layers.WORLD if value else 0

var _look := StandardMaterial3D.new()
var _wait := 0.0

static var _dots: ImageTexture


func _ready() -> void:
	collision_mask = 0
	closed = closed
	var shape := BoxShape3D.new()
	shape.size = size
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position.y = size.y * 0.5
	add_child(collider)
	_look = noise_look()
	var box := BoxMesh.new()
	box.size = size
	var visual := MeshInstance3D.new()
	visual.mesh = box
	visual.material_override = _look
	visual.position.y = size.y * 0.5
	visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(visual)


static func noise_look() -> StandardMaterial3D:
	if _dots == null:
		var image := Image.create(48, 48, false, Image.FORMAT_L8)
		for x in 48:
			for y in 48:
				image.set_pixel(x, y, Color.from_hsv(0, 0, randf() * 0.55))
		_dots = ImageTexture.create_from_image(image)
	var look := StandardMaterial3D.new()
	look.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	look.albedo_texture = _dots
	look.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	look.uv1_scale = Vector3(3, 2, 1)
	return look


func _process(delta: float) -> void:
	_wait -= delta
	if visible and _wait <= 0.0:
		_wait = 0.5 if Settings.read("less_flashing") else 0.07
		_look.uv1_offset = Vector3(randf(), randf(), 0)
