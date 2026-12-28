class_name ChasingDark
extends Node3D
## The dark follows him, and lamps die one by one. It must not touch him.

@export var speed := 3.3
@export var stop_x := INF

var running := false
var lamps: Array[Light3D] = []

var _wall: MeshInstance3D


func _ready() -> void:
	_wall = GreyBox.mesh(self, Vector3(30.0, 24.0, 7.0), Vector3(-15.0, 6.0, 0.6), Color.BLACK)
	var material: StandardMaterial3D = _wall.material_override
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_wall.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i in 7:  # A torn edge, like smoke.
		var edge := GreyBox.mesh(self, Vector3(1.6, 24.0, 7.0), Vector3(0.15 * i, 6.0, 0.6), Color(0, 0, 0, 0.3))
		var soft: StandardMaterial3D = edge.material_override
		soft.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		soft.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		edge.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	visible = false


func start(x: float) -> void:
	global_position.x = x
	visible = true
	running = true
	reset_physics_interpolation()


func stop() -> void:
	running = false
	visible = false


func _physics_process(delta: float) -> void:
	if not running or Game.busy or Game.chapter == null or Game.chapter.player.is_waking():
		return
	if global_position.x < stop_x:
		global_position.x += speed * delta
	for lamp in lamps:
		if lamp.visible and lamp.global_position.x < global_position.x + 1.5:
			lamp.visible = false
			Sounds.play(&"tick", -6.0)
	if Game.chapter.player.global_position.x < global_position.x + 0.1:
		Game.caught()
