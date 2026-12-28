class_name WheelLock
extends Area3D
## A lock with wheels of numbers or letters. Grab to use it: left and right
## choose a wheel, away and near turn it, and grab again lets go.

signal turned
signal opened

@export var answer := "345"
@export var signs := "123456789"

var wheels: Array[int] = []
var is_open := false

var _user: Player
var _chosen := 0
var _labels: Array[Label3D] = []
var _repeat := 0.0


func _ready() -> void:
	collision_layer = Layers.TRIGGER
	collision_mask = 0
	set_meta("usable", self)
	var width := answer.length() * 0.62
	var shape := BoxShape3D.new()
	shape.size = Vector3(width, 1.6, 1.4)
	var collider := CollisionShape3D.new()
	collider.shape = shape
	collider.position.z = 0.5
	add_child(collider)
	GreyBox.mesh(self, Vector3(width + 0.2, 1.1, 0.6), Vector3.ZERO, Color(0.36, 0.4, 0.46), 0.04)
	for i in answer.length():
		wheels.append(0)
		var label := Label3D.new()
		label.font_size = 150
		label.pixel_size = 0.0045
		label.outline_size = 20
		label.position = Vector3((i - (answer.length() - 1) * 0.5) * 0.6, 0.0, 0.33)
		add_child(label)
		_labels.append(label)
	_show()


func use(player: Player) -> void:
	if is_open or _user:
		return
	_user = player
	player.control = false
	_repeat = 0.25
	_show()


func _physics_process(delta: float) -> void:
	if _user == null:
		return
	_repeat = maxf(0.0, _repeat - delta)
	if _repeat <= 0.0 and (Input.is_action_just_pressed("grab") or Input.is_action_just_pressed("jump_back")):
		_let_go()
		return
	var side := Input.get_axis("move_left", "move_right")
	var up := Input.get_axis("move_near", "move_away")
	if absf(side) < 0.4 and absf(up) < 0.4:
		_repeat = minf(_repeat, 0.0)
	elif _repeat <= 0.0:
		_repeat = 0.28
		if absf(side) > absf(up):
			_chosen = clampi(_chosen + int(signf(side)), 0, wheels.size() - 1)
		else:
			wheels[_chosen] = posmod(wheels[_chosen] + int(signf(up)), signs.length())
			turned.emit()
		_show()
		if text() == answer:
			is_open = true
			_let_go()
			opened.emit()


func text() -> String:
	var result := ""
	for wheel in wheels:
		result += signs[wheel]
	return result


func show_open() -> void:
	is_open = true
	for i in answer.length():
		wheels[i] = signs.find(answer[i])
	_show()


func _let_go() -> void:
	if _user:
		_user.control = true
		_user.let_go()
	_user = null
	_show()


func _show() -> void:
	for i in _labels.size():
		_labels[i].text = signs[wheels[i]]
		_labels[i].modulate = Style.WARM if _user and i == _chosen else Color(0.75, 0.78, 0.82)
