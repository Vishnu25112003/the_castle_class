class_name LittleLight
extends Area3D
## A small floating light. When Aran finds it, it follows him. Nobody explains it.

@export var id := ""

var _follows: Player
var _place := 0
var _time := randf() * 10.0


## A light that was found before follows Aran from the start of the chapter.
static func follow(parent: Node, player: Player, place: int) -> void:
	var light := LittleLight.new()
	light._follows = player
	light._place = place
	parent.add_child(light)
	light.global_position = player.global_position + Vector3(0.0, 1.6, 0.0)
	light.reset_physics_interpolation()


func _ready() -> void:
	collision_layer = 0
	collision_mask = Layers.PLAYER
	if _follows == null and Game.is_marked("lights", id):
		queue_free()
		return
	var shape := SphereShape3D.new()
	shape.radius = 0.6
	var collider := CollisionShape3D.new()
	collider.shape = shape
	add_child(collider)
	var ball := SphereMesh.new()
	ball.radius = 0.06
	ball.height = 0.12
	ball.radial_segments = 8
	ball.rings = 4
	var visual := MeshInstance3D.new()
	visual.mesh = ball
	visual.material_override = GreyBox.material(Color(1.0, 0.88, 0.6), 2.5)
	visual.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(visual)
	body_entered.connect(_on_touched)


func _on_touched(body: Node3D) -> void:
	if _follows or not body is Player:
		return
	_follows = body
	_place = Game.now["lights"].size()
	Game.find_light(id)


func _physics_process(delta: float) -> void:
	_time += delta
	if _follows == null:
		position.y += sin(_time * 2.0) * 0.12 * delta
		return
	var angle := _place * 2.4 + _time * 0.5
	var goal := _follows.global_position + Vector3(-_follows.facing * 0.7 + cos(angle) * 0.45,
			1.7 + sin(_time * 1.7 + _place) * 0.18, sin(angle) * 0.4)
	global_position = global_position.lerp(goal, 1.0 - exp(-3.0 * delta))
