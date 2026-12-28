class_name Lightning
extends Node3D
## Lightning shows the whole tower for half a second. Then it is black again.

signal flashed

const LENGTH := 0.5

var strength := 0.0

var _left := 4.0
var _light := DirectionalLight3D.new()


func _ready() -> void:
	_light.light_color = Color(0.7, 0.8, 1.0)
	_light.rotation = Vector3(-0.75, 0.5, 0)
	_light.visible = false
	add_child(_light)


func flash() -> void:
	_left = randf_range(7.0, 12.0)
	strength = 1.0
	flashed.emit()
	get_tree().create_timer(0.7, false).timeout.connect(func(): Sounds.play(&"thunder", -5.0))


func _physics_process(delta: float) -> void:
	if not Game.busy and not Loader.busy:
		_left -= delta
		if _left <= 0.0:
			flash()
	strength = maxf(0.0, strength - delta / LENGTH)
	_light.visible = strength > 0.0
	# With "less flashing" the light rises and falls softly.
	_light.light_energy = 0.4 * sin(PI * strength) if Settings.read("less_flashing") else 1.1 * sqrt(strength)
