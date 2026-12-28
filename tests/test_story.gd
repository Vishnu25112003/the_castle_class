extends SceneTree
## Starts story_tests.gd after the game's autoloads exist. See that file.


func _initialize() -> void:
	(func(): root.add_child(load("res://tests/story_tests.gd").new())).call_deferred()
