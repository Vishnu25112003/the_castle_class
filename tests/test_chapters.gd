extends SceneTree
## Starts chapter_robot.gd after the game's autoloads exist. See that file.


func _initialize() -> void:
	(func(): root.add_child(load("res://tests/chapter_robot.gd").new())).call_deferred()
