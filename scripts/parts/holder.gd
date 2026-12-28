class_name Holder
extends Area3D
## A place for one thing: a battery socket or a TV stand. Grab puts it in or
## takes it out. With another thing in his hands, the two change places.

signal changed

## Returns true for a thing that does not belong here. It stays in his hands.
var refuses := Callable()
var accepts: Callable = func(_thing: Carryable): return true
@export var size := Vector3(1.0, 2.2, 2.4)
@export var hold_at := Vector3(0, 1.0, 0)

var thing: Carryable
## A locker keeps what it gets.
var grabs_nothing := false


func _ready() -> void:
	collision_layer = Layers.TRIGGER
	collision_mask = 0
	set_meta("usable", self)
	set_meta("takes", self)
	var shape := BoxShape3D.new()
	shape.size = size
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position = Vector3(0, size.y * 0.5, 0.6)
	add_child(collider)


func take(given: Carryable, _where: Node3D) -> bool:
	if refuses.is_valid() and refuses.call(given):
		Sounds.play(&"click", -2.0)
		Game.chapter.player.set_deferred("carried", given)
		return true
	if not accepts.call(given):
		return false
	var old := thing
	put(given)
	if old:
		Game.chapter.player.set_deferred("carried", old)
	return true


func put(given: Carryable) -> void:
	thing = given
	thing.pick_up()
	thing.global_position = to_global(hold_at)
	thing.reset_physics_interpolation()
	Sounds.play(&"click", -8.0)
	changed.emit()


func use(player: Player) -> void:
	if thing == null or grabs_nothing:
		return
	player.carried = thing
	thing = null
	Sounds.play(&"click", -12.0)
	changed.emit()


## After a checkpoint the thing is back in its place, so it is held again.
func find_again(things: Array) -> void:
	for other: Carryable in things:
		if other != Game.chapter.player.carried and other.global_position.distance_to(to_global(hold_at)) < 0.3:
			put(other)
			return
