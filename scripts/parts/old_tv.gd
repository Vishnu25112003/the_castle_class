class_name OldTv
extends Carryable
## A small old TV. It shows one short piece of a memory again and again.

var number := 0
var picture: Texture2D

var _screen := MeshInstance3D.new()


func _ready() -> void:
	super()
	reach = 0.35
	for axis: String in ["x", "y", "z"]:
		set("axis_lock_angular_" + axis, true)
	var shape := BoxShape3D.new()
	shape.size = Vector3(1.0, 0.7, 0.5)
	var collider := CollisionShape3D.new()
	collider.shape = shape
	add_child(collider)
	GreyBox.mesh(self, Vector3(1.24, 0.84, 0.5), Vector3.ZERO, Color(0.3, 0.2, 0.14), 0.05)
	var quad := QuadMesh.new()
	quad.size = Vector2(1.1, 0.7)
	_screen.mesh = quad
	_screen.position.z = 0.262
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_texture = picture
	_screen.material_override = material
	add_child(_screen)


func set_on(on: bool) -> void:
	_screen.material_override.albedo_color = Color.WHITE if on else Color(0.03, 0.03, 0.04)
