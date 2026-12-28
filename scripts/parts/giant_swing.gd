class_name GiantSwing
extends SwingRope
## A swing as tall as a tower. A push in the right moment makes it go higher.
## The seat glows when it is time to push.

signal pushed(good: bool)

const HIGH := [0.0, 0.3, 0.55, 0.82, 1.1]

var level := 0

var _amount := 0.0
var _phase := 0.0
var _seat: MeshInstance3D
var _lantern: Node3D
var _usable := Usable.new()


func _ready() -> void:
	super()
	_seat = GreyBox.mesh(_pivot, Vector3(1.5, 0.16, 0.7), Vector3(0, -length - 0.35, 0), Color(0.5, 0.36, 0.2), 0.05)
	for z: float in [-0.3, 0.3]:
		GreyBox.mesh(_pivot, Vector3(0.06, length, 0.06), Vector3(0, -length * 0.5, z), Color(0.4, 0.42, 0.45), 0.08)
	_usable.name = "Push"
	_usable.size = Vector3(3.6, 2.0, 5.0)
	_usable.used.connect(push)
	_usable.set_meta("takes", self)
	add_child(_usable)
	_usable.position = Vector3(-1.9, -length - 2.2, 0)


## The lantern hangs on the swing.
func take(thing: Carryable, _where: Node3D) -> bool:
	if _lantern or not thing.is_in_group(&"lanterns"):
		return false
	hang(thing)
	return true


func hang(thing: Carryable) -> void:
	thing.pick_up()
	_lantern = thing
	Sounds.play(&"chain")


func has_lantern() -> bool:
	return _lantern != null


func is_time() -> bool:
	return level == 0 or sin(_phase) < -0.35


func push() -> void:
	if occupied or level >= HIGH.size() - 1:
		return
	var good := is_time()
	if good:
		if level == 0:
			_phase = 0.0
		level += 1
	else:
		level = maxi(0, level - 1)
	Sounds.play(&"chain", 0.0 if good else -10.0)
	pushed.emit(good)


func _physics_process(delta: float) -> void:
	var pace := sqrt(GRAVITY / length)
	_phase = fposmod(_phase + pace * delta, TAU)
	_amount = lerpf(_amount, HIGH[level], 1.0 - exp(-1.6 * delta))
	angle = _amount * sin(_phase)
	angular_speed = _amount * pace * cos(_phase)
	_pivot.rotation.z = angle
	_seat.material_override.emission_enabled = true
	_seat.material_override.emission = Color(1.0, 0.7, 0.3)
	_seat.material_override.emission_energy_multiplier = 0.9 if is_time() and level < 4 and not occupied else 0.05
	_usable.set_enabled(not occupied and (level < HIGH.size() - 1 or _lantern == null))
	if _lantern:
		_lantern.global_position = _pivot.global_transform * Vector3(0, -length + 0.9, 0)
