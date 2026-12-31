class_name CastlePicture
extends TextureRect
## The picture behind the title: Aran in the school corridor, with the name of the game on the left.

const PICTURE := preload("res://ui/title.png")
const LOOK := preload("res://shaders/title_picture.gdshader")
## A wider screen shows dark sides, because more height would cut the name or Aran's shoes.
const MOST_HEIGHT := 1.12


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture = PICTURE
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	material = ShaderMaterial.new()
	(material as ShaderMaterial).shader = LOOK
	Settings.changed.connect(_set_moving)
	_set_moving()
	get_parent_control().resized.connect(_place)
	_place()


func _set_moving() -> void:
	(material as ShaderMaterial).set_shader_parameter("moving", 0.0 if Settings.read("less_motion") else 1.0)


## Fills the screen. What must be cut comes from the top and the right first.
func _place() -> void:
	var room := get_parent_control().size
	var picture := PICTURE.get_size()
	size = picture * minf(maxf(room.x / picture.x, room.y / picture.y), room.y * MOST_HEIGHT / picture.y)
	var extra := room - size
	position = Vector2(extra.x * (0.4 if extra.x < 0.0 else 0.5), extra.y * 0.65)
