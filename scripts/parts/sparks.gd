class_name Sparks
extends OmniLight3D
## A broken wire high on the wall. It lights the lab for a moment, and then it is
## dark again. The light changes only two times, so it is safe for the eyes.

var _wait := 5.0
var _dots := CPUParticles3D.new()


func _ready() -> void:
	light_color = Color(0.65, 0.8, 1.0)
	light_energy = 0.0
	omni_range = 13.0
	var dot := BoxMesh.new()
	dot.size = Vector3(0.05, 0.05, 0.05)
	dot.material = GreyBox.material(Color(0.8, 0.9, 1.0), 3.0)
	_dots.mesh = dot
	_dots.amount = 16
	_dots.lifetime = 0.7
	_dots.one_shot = true
	_dots.emitting = false
	_dots.explosiveness = 0.9
	_dots.spread = 80.0
	_dots.initial_velocity_min = 1.0
	_dots.initial_velocity_max = 3.0
	add_child(_dots)


func _process(delta: float) -> void:
	if Game.chapter == null or Game.busy or Game.chapter.story.playing:
		return
	_wait -= delta
	if _wait > 0.0:
		return
	_wait = randf_range(9.0, 17.0)
	global_position = Vector3(Game.chapter.player.global_position.x + randf_range(-6.0, 6.0), 7.0, -1.9)
	_dots.restart()
	Sounds.play(&"buzz", -22.0)
	var tween := create_tween()
	tween.tween_property(self, "light_energy", 1.6, 0.08)
	tween.tween_property(self, "light_energy", 0.0, 0.5)
