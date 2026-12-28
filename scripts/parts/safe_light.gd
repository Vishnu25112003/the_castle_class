class_name SafeLight
extends Node3D
## A circle of strong light. Shadows cannot enter it. This is a game rule with
## fixed sizes, so it is the same on every screen and quality setting.

const GROUP := &"safe_lights"
const HEIGHT := 9.0

@export var radius := 4.2
@export var on := true:
	set(value):
		on = value
		_show()
## A lantern shines around itself. Other lights come from above.
@export var lantern := false
@export var color := Color(1.0, 0.8, 0.45)

var _light: Light3D


static func covered(place: Vector3, tree: SceneTree, extra := 0.0) -> bool:
	for light: SafeLight in tree.get_nodes_in_group(GROUP):
		if light.on and absf(light.global_position.x - place.x) < light.radius + extra:
			return true
	return false


func _ready() -> void:
	add_to_group(GROUP)
	if lantern:
		var ball := OmniLight3D.new()
		ball.omni_range = radius * 1.35
		ball.light_energy = 2.4
		ball.position.y = 0.4
		_light = ball
	else:
		var spot := SpotLight3D.new()
		spot.position = Vector3(0, HEIGHT, 0)
		spot.rotation.x = -PI * 0.5
		spot.spot_range = HEIGHT + 4.0
		spot.spot_angle = rad_to_deg(atan2(radius, HEIGHT))
		spot.spot_attenuation = 0.4
		spot.spot_angle_attenuation = 0.25
		spot.light_energy = 5.0
		_light = spot
	_light.light_color = color
	add_child(_light)
	_show()


func _show() -> void:
	if _light:
		_light.visible = on
