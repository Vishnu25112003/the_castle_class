class_name RunningWarden
extends Node3D
## The Warden runs exactly where Aran ran. His shoelaces are open, so when he has
## gone around both pillars, they are tied, and he falls.

signal fell_down

const SPEED := 3.6
const TOUCH := 1.0
const AROUND := TAU * 0.85

var pillars: Array[Vector3] = []
var running := false
var turned: Array[float] = [0.0, 0.0]

var _trail: Array[Vector3] = []
var _step := 0.0
var _visual := GreyMonsters.warden()
var _laces: Array[MeshInstance3D] = []


func _ready() -> void:
	add_child(_visual)
	var lamp := OmniLight3D.new()
	lamp.position = Vector3(1.4, 3.0, 1.2)
	lamp.omni_range = 8.0
	lamp.light_energy = 2.0
	lamp.light_color = Color(1.0, 0.76, 0.36)
	add_child(lamp)
	for i in 2:  # The laces show how far they are wound around each pillar.
		for ring in 4:
			var lace := GreyBox.mesh(self, Vector3(1.25, 0.05, 1.25), Vector3.ZERO, Color(0.9, 0.88, 0.8), 0.5)
			lace.top_level = true
			lace.visible = false
			_laces.append(lace)
	visible = false


func run(from: Vector3) -> void:
	global_position = from
	reset_physics_interpolation()
	_trail = [Game.chapter.player.global_position]
	turned = [0.0, 0.0]
	visible = true
	running = true
	Sounds.play(&"scream", -10.0)


func _physics_process(delta: float) -> void:
	if not running or Game.chapter == null or Game.busy or Loader.busy or Game.chapter.story.playing:
		return
	var player := Game.chapter.player
	var here := player.global_position
	if _trail.is_empty() or _trail.back().distance_to(here) > 0.25:
		_trail.append(here)
	var before := global_position
	var left := SPEED * delta
	while left > 0.0 and not _trail.is_empty():
		var goal := Vector3(_trail[0].x, 0, _trail[0].z)
		var gap := global_position.distance_to(goal)
		global_position = global_position.move_toward(goal, left)
		left -= gap
		if gap <= SPEED * delta:
			_trail.pop_front()
	var way := global_position - before
	if absf(way.x) > 0.01:
		_visual.rotation.y = lerp_angle(_visual.rotation.y, 0.0 if way.x > 0.0 else PI, minf(1.0, 8.0 * delta))
	_walk(delta)
	for i in pillars.size():
		var a := before - pillars[i]
		var b := global_position - pillars[i]
		turned[i] += wrapf(atan2(b.z, b.x) - atan2(a.z, a.x), -PI, PI)
		for ring in 4:
			_laces[i * 4 + ring].visible = absf(turned[i]) > AROUND * (ring + 1) / 4.0
			_laces[i * 4 + ring].global_position = pillars[i] + Vector3(0, 0.25 + 0.16 * ring, 0)
	if turned.all(func(angle: float): return absf(angle) > AROUND):
		_fall()
	elif player.control and Vector2(here.x - global_position.x, here.z - global_position.z).length() < TOUCH:
		Game.caught()


func _walk(delta: float) -> void:
	var before := _step
	_step += SPEED * delta / 1.7
	if floori(_step) != floori(before):
		Sounds.play(&"step", -4.0)
	for side in 2:
		_visual.get_node("Foot%d" % side).position.y = maxf(0.0, sin((_step + side) * PI)) * 0.5


func _fall() -> void:
	running = false
	fell_down.emit()
	var tween := create_tween()
	tween.tween_property(_visual, "rotation:z", -PI * 0.5, 0.5).set_ease(Tween.EASE_IN)
	tween.tween_callback(func(): Sounds.play(&"thump", 6.0))
	tween.tween_interval(1.5)
	tween.tween_callback(func(): visible = false)
