class_name LineWall
extends Area3D
## A wall with one hundred lines. Aran grabs it with the wet cloth in his hands,
## chooses a line with the four directions, and grab cleans it. Jump back lets go.

signal cleaned(count: int)
signal wrong
signal finished

const COLUMNS := 5
const ROWS := 20
const STEP := Vector2(2.95, 0.26)
const LOW := 0.75
## Row from the top, column and words of the four special lines.
const SPECIAL := [[2, 3, "C8_LINE_A"], [7, 1, "C8_LINE_R"], [12, 4, "C8_LINE_A2"], [17, 2, "C8_LINE_N"]]

var count := 0
var open := false
var chosen := Vector2i(2, 10)

var _lines: Array[Label3D] = []
var _user: Player
var _repeat := 0.0
var _home := 0.0


func _ready() -> void:
	_home = position.x
	collision_layer = Layers.TRIGGER
	collision_mask = 0
	set_meta("takes", self)
	var shape := BoxShape3D.new()
	shape.size = Vector3(COLUMNS * STEP.x, 2.0, 2.2)
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position = Vector3(0, 1.0, 1.2)
	add_child(collider)
	GreyBox.mesh(self, Vector3(COLUMNS * STEP.x + 0.4, ROWS * STEP.y + 0.8, 0.1), Vector3(0, LOW + ROWS * STEP.y * 0.5, -0.02), Color(0.1, 0.12, 0.13), 0.1)
	for i in COLUMNS * ROWS:
		var label := Label3D.new()
		label.font_size = 64
		label.pixel_size = 0.0038
		label.outline_size = 0
		label.position = _at(i % COLUMNS, i / COLUMNS)
		label.text = tr("C8_LINE")
		add_child(label)
		_lines.append(label)
	for line: Array in SPECIAL:
		_lines[line[0] * COLUMNS + line[1]].text = tr(line[2])
	_show()


func _at(column: int, row: int) -> Vector3:
	return Vector3((column - (COLUMNS - 1) * 0.5) * STEP.x, LOW + (ROWS - 1 - row) * STEP.y, 0.05)


func take(given: Carryable, _where: Node3D) -> bool:
	if open or _user or not String(given.name) == "Cloth":
		return false
	_user = Game.chapter.player
	_user.set_deferred("carried", given)
	_user.control = false
	_repeat = 0.3
	_show()
	return true


func _physics_process(delta: float) -> void:
	if _user == null or Game.busy:
		return
	_repeat = maxf(0.0, _repeat - delta)
	if Input.is_action_just_pressed("jump_back") or Input.is_action_just_pressed("jump"):
		_let_go()
		return
	if Input.is_action_just_pressed("grab") and _repeat <= 0.0:
		_clean()
		return
	var side := Input.get_axis("move_left", "move_right")
	var up := Input.get_axis("move_near", "move_away")
	if absf(side) < 0.4 and absf(up) < 0.4:
		_repeat = 0.0
	elif _repeat <= 0.0:
		_repeat = 0.2
		if absf(side) > absf(up):
			chosen.x = clampi(chosen.x + int(signf(side)), 0, COLUMNS - 1)
		else:
			chosen.y = clampi(chosen.y - int(signf(up)), 0, ROWS - 1)
		Sounds.play(&"click", -20.0)
		_show()


func _clean() -> void:
	var line := _lines[chosen.y * COLUMNS + chosen.x]
	if not line.visible:
		return
	if chosen == Vector2i(SPECIAL[count][1], SPECIAL[count][0]):
		line.visible = false
		count += 1
		Sounds.play(&"hush", -4.0)
		cleaned.emit(count)
		if count == SPECIAL.size():
			open = true
			_let_go()
			finished.emit()
	else:  # The wall fights back: the lines he cleaned are there again.
		count = 0
		Sounds.play(&"scratch", 0.0)
		Sounds.play(&"thump", -2.0)
		for other in _lines:
			other.visible = true
		var tween := create_tween()
		for k in 6:
			tween.tween_property(self, "position:x", _home + (0.08 if k % 2 == 0 else -0.08), 0.05)
		tween.tween_property(self, "position:x", _home, 0.05)
		wrong.emit()


func _let_go() -> void:
	if _user:
		_user.control = true
		_user.let_go()
	_user = null
	_show()


func _show() -> void:
	for i in _lines.size():
		var here := _user != null and i == chosen.y * COLUMNS + chosen.x
		_lines[i].modulate = Style.WARM if here else Color(0.62, 0.66, 0.68)
		_lines[i].position.z = 0.35 if here else 0.05
		_lines[i].scale = Vector3.ONE * (1.35 if here else 1.0)


func show_open() -> void:
	open = true
	count = 4
	visible = false
	collision_layer = 0
