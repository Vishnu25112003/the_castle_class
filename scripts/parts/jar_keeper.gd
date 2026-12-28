class_name JarKeeper
extends Monster
## The Librarian again, and faster. She cannot leave a jar on the floor. When all
## jars are back the shelf stands again, so it can always be pushed once more.

signal tidy

const EACH := 1.7

var shelf_x := 29.0
var jars: Array[Node3D] = []

var _left := 0
var _holding := false


func _init() -> void:
	visual = GreyMonsters.librarian()
	walk_speed = 3.2
	chase_speed = 6.4


func jars_fell() -> void:
	_left = jars.size()
	_holding = false
	attention = 0.0
	enter(State.BUSY)


func _act(player: Player, delta: float) -> void:
	if state != State.BUSY:
		super(player, delta)
		return
	if _left == 0:
		tidy.emit()
		enter(State.RETURNING)
		return
	var jar := jars[_left - 1]
	if not _holding:
		if walk_to(jar.global_position.x, 5.5, delta) and _time > 0.6:
			_holding = true
			_time = 0.0
			Sounds.play(&"glass", -16.0)
	else:
		walk_to(shelf_x + 0.8, 4.0, delta)
		jar.global_position = global_position + Vector3(0.6 * facing, 2.4, 0.3)
		if _time > EACH:
			jar.visible = false
			_left -= 1
			_holding = false
			_time = 0.0
