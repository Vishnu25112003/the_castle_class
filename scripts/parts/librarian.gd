class_name Librarian
extends Monster
## She hears quick steps. She cannot leave a book on the floor: she picks it up,
## smells it, and puts it back in exactly the right place. That takes 15 seconds.

const BUSY_SECONDS := 15.0
const GROUP := &"library_books"

## A book lower than this is on the floor.
@export var floor_y := 0.0

var book: Node3D

var _holding := false


func _init() -> void:
	visual = GreyMonsters.librarian()


## Every book that has a right place must be told here.
static func add_book(thing: Node3D) -> void:
	thing.add_to_group(GROUP)
	thing.set_meta("home", thing.position)


func _is_lost(thing: Node3D) -> bool:
	if thing.has_meta("safe") or thing == Game.chapter.player.carried:
		return false
	if thing is Carryable and (thing.freeze or thing.linear_velocity.length() > 0.4):
		return false
	var home: Vector3 = thing.get_meta("home")
	return thing.global_position.y < floor_y + 0.75 and thing.global_position.distance_to(home) > 1.0 \
			and thing.global_position.x > from_x - 2.0 and thing.global_position.x < to_x + 2.0


func _act(player: Player, delta: float) -> void:
	if state != State.BUSY:
		for thing in get_tree().get_nodes_in_group(GROUP):
			if _is_lost(thing):
				book = thing
				_holding = false
				attention = 0.0
				enter(State.BUSY)
				break
	if state != State.BUSY:
		super(player, delta)
		return
	if not is_instance_valid(book) or (not _holding and book == player.carried):
		enter(State.RETURNING)
		return
	var home: Vector3 = book.get_meta("home")
	if not _holding:
		if walk_to(book.global_position.x, walk_speed * 2.0, delta):
			_holding = true
			_take()
	elif _time > 7.0 and walk_to(home.x, walk_speed * 2.0, delta) and _time > BUSY_SECONDS:
		put_back(book)
		_holding = false
		enter(State.RETURNING)
	if _holding:
		book.global_position = global_position + Vector3(0.6 * facing, 2.6, 0.3)


func _take() -> void:
	if book is Carryable:
		book.pick_up()
	else:
		book.process_mode = Node.PROCESS_MODE_DISABLED


static func put_back(thing: Node3D) -> void:
	var home: Vector3 = thing.get_meta("home")
	if thing is Carryable:
		thing.let_go(home, Vector3.ZERO)
	else:
		thing.process_mode = Node.PROCESS_MODE_INHERIT
		thing.velocity = Vector3.ZERO
		thing.global_position = home
		thing.reset_physics_interpolation()


## She sits down and cries quietly. Nothing can wake her from it.
func cry() -> void:
	enter(State.SCRIPTED)
	attention = 0.0
	visual.rotation.y = -PI * 0.5
	visual.position.y = -1.15
	visual.get_node("Head").rotation.z = -0.6
