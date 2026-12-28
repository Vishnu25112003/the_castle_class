class_name JarLights
extends Node3D
## Hundreds of glass jars with a memory light in each. They are drawn in two
## calls only, so a phone can show them all.

const COUNT := 1300

@export var from_x := -14.0
@export var to_x := 262.0

var brightness := 1.0:
	set(value):
		brightness = value
		_light.emission_energy_multiplier = 0.7 * value

var _light := GreyBox.material(Color(1.0, 0.74, 0.36), 0.7)
var _lights := MultiMesh.new()
var _glass := MultiMesh.new()
var _places: Array[Vector3] = []
var _flying := -1.0


func _ready() -> void:
	var dice := RandomNumberGenerator.new()
	dice.seed = 41  # The same stars every time.
	for i in COUNT:
		_places.append(Vector3(dice.randf_range(from_x, to_x), 0.9 + 1.15 * dice.randi_range(0, 9), -5.5 - 1.6 * dice.randi_range(0, 3)))
	var ball := SphereMesh.new()
	ball.radius = 0.075
	ball.height = 0.16
	ball.radial_segments = 8
	ball.rings = 4
	var jar := CylinderMesh.new()
	jar.bottom_radius = 0.22
	jar.top_radius = 0.17
	jar.height = 0.6
	jar.radial_segments = 8
	jar.rings = 0
	var glass := GreyBox.material(Color(0.45, 0.55, 0.75, 0.13))
	glass.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_fill(_lights, ball, _light)
	_fill(_glass, jar, glass)


func _fill(many: MultiMesh, shape: Mesh, look: Material) -> void:
	many.transform_format = MultiMesh.TRANSFORM_3D
	many.mesh = shape
	many.instance_count = COUNT
	for i in COUNT:
		many.set_instance_transform(i, Transform3D(Basis(), _places[i]))
	var visual := MultiMeshInstance3D.new()
	visual.multimesh = many
	visual.material_override = look
	visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(visual)


## The small scare: every light is gone for three seconds.
func go_out() -> void:
	Sounds.play(&"click")
	brightness = 0.0
	await get_tree().create_timer(3.0, false).timeout
	if is_inside_tree():
		brightness = 1.0


## All the jars break, and the lights fly away like birds.
func fly() -> void:
	_glass.visible_instance_count = 0
	_flying = 0.0
	Sounds.play(&"glass", 2.0)


func _process(delta: float) -> void:
	if _flying < 0.0:
		return
	_flying += delta
	for i in COUNT:
		var away := _flying * (0.7 + 0.25 * (i % 5))
		var place := _places[i] + Vector3(sin(_flying * 2.0 + i) * 0.6 + away * 0.3 * (i % 3 - 1), away * 0.8, away * 1.1)
		_lights.set_instance_transform(i, Transform3D(Basis(), place))
