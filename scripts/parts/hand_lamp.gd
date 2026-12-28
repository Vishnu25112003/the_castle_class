class_name HandLamp
extends Carryable
## A lamp that opens and closes with the torch button while Aran holds it.
## Open, it is a safe light: Shadows cannot come near.

signal turned(open: bool)

var light := SafeLight.new()


func _ready() -> void:
	super()
	reach = 0.25
	for axis: String in ["x", "y", "z"]:
		set("axis_lock_angular_" + axis, true)
	GreyBox.fill(self, Vector3(0.34, 0.46, 0.34), Color(0.3, 0.22, 0.12))
	get_child(1).scale = Vector3(0.72, 0.68, 0.72)
	SmallThings.lantern_frame(self, Vector3(0.36, 0.48, 0.36))
	light.lantern = true
	light.radius = 3.6
	light.on = true
	add_child(light)
	_show()


func is_held() -> bool:
	return Game.chapter != null and Game.chapter.player.carried == self


func is_open() -> bool:
	return light.on


func set_open(open: bool) -> void:
	if light.on == open:
		return
	light.on = open
	Sounds.play(&"click", -6.0)
	_show()
	turned.emit(open)


func _show() -> void:
	(get_child(1) as MeshInstance3D).material_override = \
			GreyBox.material(Color(1.0, 0.78, 0.35) if light.on else Color(0.3, 0.22, 0.12), 1.6 if light.on else 0.12)


func _physics_process(delta: float) -> void:
	super(delta)
	if Game.chapter == null:
		return
	var player := Game.chapter.player
	player.set_ability(&"torch", not is_held())
	if is_held() and player.control and Input.is_action_just_pressed("torch"):
		set_open(not light.on)
