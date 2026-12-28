class_name ShelfBook
extends StaticBody3D
## A giant book in a shelf. Out, it is a step. In, it is flat like the wall.
## Red books can be pulled. Each red book moves a blue one.

signal pulled(book: ShelfBook)

const DEPTH := 1.3

@export var size := Vector3(1.4, 0.5, DEPTH)
@export var red := false
@export var out := false

var _area := Area3D.new()
var _visual: MeshInstance3D
var _out_z := 0.0
var _tremble := 0.0


func _ready() -> void:
	collision_layer = Layers.WORLD
	collision_mask = 0
	_out_z = position.z
	var color := Color(0.6, 0.1, 0.1) if red else Color(0.13, 0.22, 0.55)
	GreyBox.fill(self, size, color)
	_visual = get_child(1)
	_visual.material_override = GreyBox.material(color, 0.12)
	if red:
		_area.collision_layer = Layers.TRIGGER
		_area.collision_mask = 0
		_area.set_meta("usable", self)
		var shape := BoxShape3D.new()
		shape.size = Vector3(size.x, size.y, 2.0)
		var collider := CollisionShape3D.new()
		collider.shape = shape
		_area.add_child(collider)
		add_child(_area)
		_area.top_level = true
		_area.global_position = Vector3(global_position.x, global_position.y, global_position.z + 0.5)
	set_out(out, 0.0)


func use(_player: Player) -> void:
	if red and not out:
		pulled.emit(self)


func set_out(value: bool, seconds := 0.3) -> void:
	out = value
	_area.collision_layer = 0 if out else Layers.TRIGGER
	var goal := _out_z if out else _out_z - DEPTH + 0.06
	if seconds <= 0.0:
		position.z = goal
	else:
		create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS).tween_property(self, "position:z", goal, seconds)


## It shakes a little when the red book that moves it is near his hand.
func tremble() -> void:
	_tremble = 0.12


func _physics_process(delta: float) -> void:
	_tremble = maxf(0.0, _tremble - delta)
	_visual.position.x = 0.035 * sin(Time.get_ticks_msec() * 0.06) if _tremble > 0.0 else 0.0
