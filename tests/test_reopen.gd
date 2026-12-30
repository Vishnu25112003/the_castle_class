extends SceneTree
## Starts reopen_robot.gd after the game's autoloads exist. See that file.


func _initialize() -> void:
	(func(): root.add_child(load("res://tests/reopen_robot.gd").new())).call_deferred()
