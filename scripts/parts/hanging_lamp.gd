class_name HangingLamp
extends Node3D
## A metal lamp on a long rope. Its bulb shines only while its light is on.

var _light: OmniLight3D
var _bulb: MeshInstance3D
var _on := true


static func around(light: OmniLight3D) -> HangingLamp:
	var lamp := HangingLamp.new()
	lamp._light = light
	lamp.position = light.position
	return lamp


func _ready() -> void:
	SchoolThings.round_bar(self, Vector3(0, 0.3, 0), Vector3(0, 11.0, 0), 0.02, Color(0.05, 0.05, 0.05))
	SchoolThings.round_bar(self, Vector3(0, 0.02, 0), Vector3(0, 0.34, 0), 0.42, Color(0.17, 0.2, 0.2), 0.08)
	_bulb = Face.ball(self, Vector3(0.2, 0.24, 0.2), Vector3(0, -0.02, 0), _light.light_color, 1.7)


func _process(_delta: float) -> void:
	var on := is_instance_valid(_light) and _light.is_visible_in_tree() and _light.light_energy > 0.25
	if on != _on:
		_on = on
		_bulb.material_override.emission_energy_multiplier = 1.7 if on else 0.0
