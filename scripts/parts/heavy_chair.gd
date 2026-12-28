class_name HeavyChair
extends Area3D
## A chair that feels weight. It can hold a school bag, or Aran himself.

var number := 1
var bag: Carryable
var sitter: Player

var _wait := 0.0


func _ready() -> void:
	collision_layer = Layers.TRIGGER
	collision_mask = 0
	set_meta("usable", self)
	set_meta("takes", self)
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.1, 1.8, 2.0)
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position = Vector3(0, 0.9, 0.5)
	add_child(collider)
	var wood := Color(0.36, 0.27, 0.2)
	GreyBox.mesh(self, Vector3(1.1, 0.1, 0.9), Vector3(0, 0.75, 0), wood)
	GreyBox.mesh(self, Vector3(1.0, 0.75, 0.08), Vector3(0, 1.75, -0.45), wood)
	GreyBox.mesh(self, Vector3(1.0, 0.16, 0.08), Vector3(0, 1.1, -0.45), wood)
	for side: float in [-0.5, 0.5]:
		SchoolThings.round_bar(self, Vector3(side, 0.05, -0.42), Vector3(side, 2.25, -0.47), 0.055, wood)
	for x: float in [-0.48, 0.48]:
		SchoolThings.round_bar(self, Vector3(x, 0, 0.36), Vector3(x, 0.72, 0.36), 0.045, wood, 0.06)
		SchoolThings.round_bar(self, Vector3(x, 0.3, -0.42), Vector3(x, 0.3, 0.36), 0.025, wood)
	var label := Label3D.new()
	label.text = str(number)
	label.font_size = 130
	label.pixel_size = 0.005
	label.position = Vector3(0, 1.75, -0.38)
	label.modulate = Color(0.85, 0.82, 0.7)
	add_child(label)


func is_heavy() -> bool:
	return sitter != null or (bag != null and bag != Game.chapter.player.carried)


func take(thing: Carryable, _where: Node3D) -> bool:
	if is_heavy() or not thing.heavy:
		return false
	bag = thing
	bag.pick_up()
	bag.global_position = global_position + Vector3(0, 1.1, 0.05)
	bag.reset_physics_interpolation()
	Sounds.play(&"creak", -10.0)
	return true


func use(player: Player) -> void:
	if bag:
		player.carried = bag
		bag = null
	elif sitter == null:
		sitter = player
		_wait = 0.2
		player.hold_still()
		player.model.act = &"sit"
		player.global_position = global_position + Vector3(0, 0.35, 0.1)


func stand_up() -> void:
	if sitter == null:
		return
	sitter.model.act = &""
	sitter.global_position = global_position + Vector3(0, 0.03, 1.0)
	sitter.let_go()
	sitter = null


func _physics_process(delta: float) -> void:
	if sitter == null:
		return
	if sitter.state != Player.State.HELD:
		sitter.model.act = &""
		sitter = null
		return
	_wait -= delta
	if _wait <= 0.0 and sitter.control and (Input.is_action_just_pressed("grab") or Input.is_action_just_pressed("jump")):
		stand_up()
