extends Chapter
## A small chapter for testing every shared part. Not part of the story.
## Little Light, block puzzle, small scare, four attacks, then a story scene.


class PlatePuzzle:
	extends Puzzle
	var block: PushBlock
	var door: Node3D

	func _physics_process(delta: float) -> void:
		super(delta)
		if state != State.SOLVED and block.is_on_floor() and absf(block.global_position.x - global_position.x) < 0.3:
			solve()

	func _show_solved() -> void:
		door.position.y = -20.0

	func _on_reset() -> void:
		block.global_position = Vector3(4.0, 0.52, 0.0)


var ball: Node3D


func _start_place() -> Vector3:
	return Vector3(-2.0, 0.1, 0.0)


func _build() -> void:
	GreyBox.solid(self, Vector3(72, 1, 4), Vector3(28, 0, 0))
	GreyBox.solid(self, Vector3(72, 9, 0.5), Vector3(28, 9, -2.25), GreyBox.WALL)
	GreyBox.barrier(self, Vector3(72, 20, 0.5), Vector3(28, 15, 2.25))
	for x: float in [-7.0, 63.0]:
		GreyBox.solid(self, Vector3(1, 9, 4), Vector3(x, 9, 0), GreyBox.WALL)
	for x: float in [7.0, 20.0, 48.0]:
		var lamp := OmniLight3D.new()
		lamp.position = Vector3(x, 3.6, -1.2)
		lamp.light_color = Color(1.0, 0.72, 0.38)
		lamp.light_energy = 2.0
		lamp.omni_range = 6.0
		add_child(lamp)

	var light := LittleLight.new()
	light.id = "test_light"
	light.position = Vector3(1.0, 1.2, 0.6)
	add_child(light)

	var block := PushBlock.new()
	block.name = "Block"
	GreyBox.fill(block, Vector3.ONE, GreyBox.FURNITURE)
	block.position = Vector3(4.0, 0.52, 0.0)
	add_child(block)
	var puzzle := PlatePuzzle.new()
	puzzle.name = "PlatePuzzle"
	puzzle.id = "test_puzzle"
	puzzle.clue = "TEST_CLUE"
	puzzle.next_place = Vector3(11.5, 0.1, 0.0)
	puzzle.position = Vector3(7.0, 0.0, 0.0)
	puzzle.block = block
	GreyBox.mesh(puzzle, Vector3(1.2, 0.02, 1.2), Vector3(0, 0.01, 0), Style.WARM, 0.4)
	puzzle.door = GreyBox.solid(self, Vector3(0.5, 9, 4), Vector3(9.6, 9, 0), GreyBox.WALL)
	add_child(puzzle)
	puzzle.start()

	ball = GreyBox.mesh(self, Vector3.ONE * 0.4, Vector3(17.5, 0.2, -1.4), Color(0.5, 0.2, 0.2), 0.1)
	var scare := SmallScare.new()
	scare.id = "test_scare"
	scare.position = Vector3(14.5, 0, 0)
	scare.happened.connect(func(): create_tween().tween_property(ball, "position:x", 15.2, 1.4))
	add_child(scare)

	_attack("teach", 20.0, HorrorAttack.From.FRONT, HorrorAttack.Ending.RUNS_AWAY, [HorrorAttack.Jump.BACK], true)
	_attack("behind", 28.0, HorrorAttack.From.BEHIND, HorrorAttack.Ending.DISAPPEARS, [HorrorAttack.Jump.BACK])
	_attack("double", 36.0, HorrorAttack.From.ABOVE, HorrorAttack.Ending.BREAKS, [HorrorAttack.Jump.BACK, HorrorAttack.Jump.BACK])
	_attack("side", 44.0, HorrorAttack.From.FRONT, HorrorAttack.Ending.BREAKS, [HorrorAttack.Jump.BACK, HorrorAttack.Jump.SIDE])

	var scene := SmallScare.new()  # A plain trigger is enough here.
	scene.id = "test_scene_trigger"
	scene.position = Vector3(52, 0, 0)
	scene.happened.connect(play_test_scene)
	add_child(scene)


func _attack(id: String, x: float, from: HorrorAttack.From, ending: HorrorAttack.Ending,
		jumps: Array[HorrorAttack.Jump], teaches := false) -> void:
	var attack := HorrorAttack.new()
	attack.name = "Attack_" + id
	attack.id = "test_" + id
	attack.from = from
	attack.ending = ending
	attack.jumps = jumps
	attack.teaches = teaches
	attack.position.x = x
	add_child(attack)


func play_test_scene() -> void:
	await story.play("test_scene", [
		{"walk": true},
		{"say": "TEST_LINE_1", "by": &"aran", "pause": 0.5},
		{"walk": false},
		{"close": 1.0},
		{"wait": 1.5},
		{"tv": 0.9, "clarity": 0.1, "time": 2.0},
		{"memory": 0.5},
		{"learn": &"aran"},
		{"say": "TEST_LINE_2", "by": &"aran"},
	])
