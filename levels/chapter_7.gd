extends Chapter
## Chapter 7: The school hostel, in grey.
## Order: S10, P27, A17, P28, A18, P29, A19, P30, A20, P31, S11.
## Upstairs: the long sleeping room and the laundry hole. Downstairs: clothes,
## washroom, and the second, smaller sleeping room (the owner's yes, Phase 11).

const LANE := -3.8  ## The Warden walks here, behind the beds.
const DOWN := -10.0
const PITCH := 3.6
const FIRST := 8.0
const EMPTY := [7, 4, 1]
const WALL := Color(0.2, 0.21, 0.25)
const WOOD := Color(0.3, 0.23, 0.18)
const PIPE_X := 56.0

var warden := Warden.new()
var beds: Array[GiantBed] = []


func _start_place() -> Vector3:
	return Vector3(0.0, 0.05, 0.6)


func _build() -> void:
	_room(-4.0, 57.0, 0.0)
	_room(57.0, 60.0, 0.0, false)
	_room(60.0, 63.0, 0.0)
	_room(56.0, 176.0, DOWN)
	for x: float in [-4.5, 63.5]:
		GreyBox.solid(self, Vector3(1, 12, 8), Vector3(x, 11, -1.5), WALL)
	for x: float in [55.5, 176.5]:
		GreyBox.solid(self, Vector3(1, 8.5, 8), Vector3(x, DOWN + 8.0, -1.5), WALL)
	warden.position = Vector3(62, 0, LANE)
	warden.is_covered = _is_covered
	add_child(warden)
	_twelve_beds()
	_sheet_rope()
	_clothes()
	_washroom()
	_four_lockers()
	_shoes()


func _is_covered(who: Player) -> bool:
	return beds.any(func(bed): return bed.is_over(who.global_position))


## The room is deeper than Aran can walk, so the Warden has his own way.
func _room(from: float, to: float, y: float, floor_here := true) -> void:
	var pieces := maxi(1, ceili((to - from) / 14.0))
	var length := (to - from) / pieces
	for i in pieces:
		var x := from + (i + 0.5) * length
		if floor_here:
			GreyBox.solid(self, Vector3(length, 1, 7.6), Vector3(x, y, -1.3))
		GreyBox.solid(self, Vector3(length, 9, 0.5), Vector3(x, y + 8.4, -5.35), WALL)
	GreyBox.barrier(self, Vector3(to - from, 9, 0.5), Vector3((from + to) * 0.5, y + 8.4, 2.75))
	GreyBox.barrier(self, Vector3(to - from, 9, 0.3), Vector3((from + to) * 0.5, y + 8.4, -2.75))


func _zone(from: float, to: float, y: float, distance: float, height: float) -> void:
	var zone := CameraZone.new()
	zone.size = Vector3(to - from, 8.0, 8.0)
	zone.position = Vector3((from + to) * 0.5, y + 3.5, 0)
	zone.distance = distance
	zone.height = height
	add_child(zone)


func _bed(x: float, y := 0.0) -> GiantBed:
	var bed := GiantBed.new()
	bed.position = Vector3(x, y, 0)
	add_child(bed)
	beds.append(bed)
	return bed


func _attack(number_of: int, x: float, y: float, needs: String, from: HorrorAttack.From, ending: HorrorAttack.Ending,
		look: Node3D, seconds := 2.0) -> HorrorAttack:
	var attack := HorrorAttack.new()
	attack.name = "Attack%d" % number_of
	attack.id = "c7_a%d" % number_of
	attack.chapter_number = 7
	attack.size = Vector3(1, 6, 8)
	attack.position = Vector3(x, y, 0)
	attack.needs = needs
	attack.from = from
	attack.ending = ending
	attack.warning_seconds = seconds
	attack.visual = look
	add_child(attack)
	return attack


func _keep(title: String, place: Vector3, size: Vector3, color: Color, glow := 0.25) -> Carryable:
	var thing := Carryable.new()
	thing.name = title
	thing.reach = 0.25
	for axis: String in ["x", "y", "z"]:
		thing.set("axis_lock_angular_" + axis, true)
	GreyBox.fill(thing, size, color)
	(thing.get_child(1) as MeshInstance3D).material_override = GreyBox.material(color, glow)
	SmallThings.dress(thing, title, size, color, glow)
	thing.position = place
	add_child(thing)
	return thing


# --- Scene 10 and Puzzle 27 -------------------------------------------------------------------

class CountPuzzle:
	extends Puzzle
	const EVERY := 60.0
	var warden: Warden
	var row: Array[GiantBed] = []
	var timer := EVERY
	var count := 0
	var angry := false

	func ready_to_count() -> bool:
		return row.all(func(bed): return bed.is_full())

	func _physics_process(delta: float) -> void:
		super(delta)
		if state != State.ACTIVE or Game.chapter == null or Game.busy or Loader.busy or Game.chapter.story.playing \
				or not Game.is_marked("seen", "c7_scene_10"):
			return
		if warden.away:
			var before := timer
			timer -= delta
			if ready_to_count():  # Everybody is in bed. He comes at once.
				timer = minf(timer, 5.0)
			if timer < 4.0 and floori(timer * 2.0) != floori(before * 2.0):
				Sounds.play(&"step", lerpf(-4.0, -20.0, clampf(timer / 4.0, 0.0, 1.0)))
			if timer <= 0.0:
				come()

	## From the right end to the left end and back. He counts on the way in.
	func come() -> void:
		count = 0
		angry = false
		var route: Array[float] = [62.0]
		for i in range(11, -1, -1):
			route.append(row[i].global_position.x)
		route.append(62.0)
		warden.at_stop = _stop
		if not warden.finished.is_connected(_gone):
			warden.finished.connect(_gone)
		warden.walk(route, 5.5)

	func _stop(stop: int) -> float:
		if stop > 12:
			return 0.0
		var bed := row[12 - stop]
		if not angry and bed.is_full():
			count += 1
			warden.say(str(count))
			if count < 12:  # The last one is in "Twelve. Good."
				Sounds.speak("C7_COUNT_%d" % count)
			Sounds.play(&"tick", -6.0)
			if count == 12:
				Game.chapter.story.whisper("C7_TWELVE", &"warden")
				warden.blind = true  # He is happy, and sees nothing more.
				return 1.2
			return 0.3
		if not angry:  # Somebody is missing!
			angry = true
			warden.say("!")
			warden.roar()
			warden.speed = 7.0
			return 1.2
		return 0.15

	func _gone() -> void:
		if state != State.ACTIVE:
			return
		warden.leave()
		warden.blind = false
		timer = EVERY
		if count == 12:
			solve()

	func _show_solved() -> void:
		for bed in row:
			if bed.inside == GiantBed.Inside.NOBODY:
				bed.inside = GiantBed.Inside.PILLOWS
				bed.cover = "blanket"
				bed.show_state()

	func _prepare_next() -> void:
		Game.chapter.player.model.act = &""


func _twelve_beds() -> void:
	var puzzle := CountPuzzle.new()
	puzzle.name = "Twelve"
	puzzle.id = "c7_p27"
	puzzle.clue = "C7_P27_CLUE"
	puzzle.next_place = Vector3(43.0, 0.05, 0.9)
	puzzle.warden = warden
	var filled := 0
	for i in 12:
		var bed := _bed(FIRST + i * PITCH)
		bed.name = "Bed%d" % (i + 1)
		if i in EMPTY:
			var done := Game.is_marked("seen", "c7_pillows_%d" % i)
			filled += int(done)
			bed.inside = GiantBed.Inside.PILLOWS if done else GiantBed.Inside.NOBODY
			bed.show_state()
			bed.gets = func(which: GiantBed, thing: Carryable) -> bool:
				if which.is_full() or not String(thing.name).begins_with("Pillows"):
					return false
				which.inside = GiantBed.Inside.PILLOWS
				which.show_state()
				Sounds.play(&"hush", -6.0)
				thing.queue_free()
				puzzle.progress()
				Game.mark("seen", "c7_pillows_%d" % i)
				_save_soon.call_deferred()
				return true
		puzzle.row.append(bed)
	# The cupboard: four pillows, two at a time.
	GreyBox.solid(self, Vector3(1.8, 0.6, 1.0), Vector3(3.6, 0.6, -1.9), WOOD)
	GreyBox.mesh(self, Vector3(1.8, 3.4, 0.15), Vector3(3.6, 1.7, -2.45), WOOD)
	if not Game.is_finished("c7_p27"):
		for i in 2 - filled:
			_keep("Pillows%d" % (i + 1), Vector3(3.2 + i * 0.8, 0.95, -1.8), Vector3(0.6, 0.5, 0.45), Color(0.85, 0.85, 0.82))
	# One old, torn pillow. It is too flat for a bed, but something shines in it.
	if not Game.is_marked("lights", "c7_pillow"):
		var torn := Usable.new()
		torn.name = "TornPillow"
		torn.size = Vector3(0.8, 1.6, 1.6)
		torn.position = Vector3(-2.4, 0, -1.3)
		GreyBox.mesh(torn, Vector3(0.8, 0.2, 0.5), Vector3(0, 0.1, 0), Color(0.8, 0.75, 0.6), 0.3)
		torn.used.connect(func():
			torn.queue_free()
			Sounds.play(&"hush")
			add_light("c7_pillow", torn.position + Vector3(0, 0.7, 0.9)))
		add_child(torn)
	add_child(puzzle)
	puzzle.start()
	_zone(-4.0, 63.0, 0.0, 12.5, 3.4)
	add_lamp(Vector3(3.6, 3.6, -1.0), 0.8, 5.0)
	add_lamp(Vector3(50.0, 5.5, -3.0), 0.7, 7.0, Color(0.5, 0.62, 1.0))
	add_trigger("c7_scene_10_start", 1.5, _scene_10)


## Saves only when nothing is half done and the Warden is far away.
func _save_soon() -> void:
	await get_tree().physics_frame
	if is_inside_tree() and not Game.busy and warden.away and player.is_on_floor():
		Game.silent_checkpoint()


func _scene_10() -> void:
	warden.blind = true
	warden.away = false
	warden.visible = true
	warden.position.x = 24.0
	var walking := create_tween()
	walking.tween_property(warden, "position:x", 10.5, 7.5)
	await story.play("c7_scene_10", [
		{"close": 0.35},
		{"do": func():
			player.facing = 1.0
			player.model.act = &"hush"
			Sounds.play(&"step", -10.0)},
		{"wait": 1.2},
		{"do": func(): Sounds.play(&"step", -6.0)},
		{"wait": 1.2},
		{"do": func(): Sounds.play(&"step", -2.0)},
		{"say": "C7_S10_COUNT", "by": &"warden"},
		{"wait": 1.2},
		{"do": func():
			walking.kill()
			warden.say("!")
			warden.roar()},
		{"wait": 1.4},
		{"do": func(): player.model.act = &""},
	])
	if not is_inside_tree():
		return
	# He goes back to the door, and starts again in 60 seconds.
	warden.at_stop = Callable()
	warden.walk([warden.position.x, 62.0] as Array[float], 9.0)
	warden.finished.connect(func():
		warden.leave()
		warden.blind = false, CONNECT_ONE_SHOT)
	Game.silent_checkpoint()


# --- Attack 17 and Puzzle 28 --------------------------------------------------------------------

class SheetPuzzle:
	extends Puzzle
	const EVERY := 20.0
	var warden: Warden
	var row: Array[GiantBed] = []
	var hung := 0
	var timer := 12.0
	var show_rope: Callable
	var held: Dictionary = {}  ## Sheet -> the bed it came from.

	func _physics_process(delta: float) -> void:
		super(delta)
		if state != State.ACTIVE or not Game.is_finished("c7_a17") or Game.chapter == null or Game.busy or Loader.busy:
			return
		if warden.away and Game.chapter.player.state != Player.State.HELD:
			var before := timer
			timer -= delta
			if timer < 4.0 and floori(timer * 2.0) != floori(before * 2.0):
				Sounds.play(&"step", lerpf(-4.0, -20.0, clampf(timer / 4.0, 0.0, 1.0)))
			if timer <= 0.0:
				warden.at_stop = _stop
				if not warden.finished.is_connected(_gone):
					warden.finished.connect(_gone)
				# He goes from the left door to the right one, and faster each time.
				warden.walk([-3.5, 26.0, 29.6, 33.2, 36.8, 40.4, 44.0, 47.6, 62.0] as Array[float], 5.0 + hung)

	func _stop(stop: int) -> float:
		if stop < 8 and stop > 0:
			for bed in row:
				if absf(bed.global_position.x - warden.global_position.x) < 0.5 and bed.cover == "":
					_cover_again(bed)
					return 2.0
		return 0.0

	## He sees a child with no sheet. He takes the sheet back.
	func _cover_again(bed: GiantBed) -> void:
		warden.roar()
		warden.say("!")
		bed.cover = "blanket"
		bed.show_state()
		for sheet: Variant in held.keys():
			if held[sheet] == bed:
				held.erase(sheet)
				if is_instance_valid(sheet):
					if Game.chapter.player.carried == sheet:
						Game.chapter.player.carried = null
					sheet.queue_free()
				return
		hung = maxi(0, hung - 1)
		show_rope.call()

	func _gone() -> void:
		if state == State.ACTIVE:
			warden.leave()
			timer = EVERY - 3.0 * hung

	func _show_solved() -> void:
		hung = 3
		warden.leave()
		show_rope.call()


func _sheet_rope() -> void:
	# Bed thirteen. It was not there before.
	var thirteen := _bed(FIRST + 12 * PITCH)
	thirteen.name = "Bed13"
	var there := func(): 
		var here := Game.is_finished("c7_p27")
		thirteen.visible = here
		thirteen._body.collision_layer = Layers.WORLD if here else 0
	there.call()
	thirteen.grabbed = func(_bed_there): return true
	var attack := _attack(17, FIRST + 12 * PITCH - 0.6, 0, "c7_p27", HorrorAttack.From.AWAY, HorrorAttack.Ending.RUNS_AWAY, Creatures.doll(), 3.0)
	attack.warned.connect(func():
		thirteen._cover.create_tween().tween_property(thirteen._cover, "position:x", 1.6, 2.6))
	attack.screamed.connect(func(): thirteen._child.visible = false)
	if Game.is_marked("attacks", "c7_a17"):
		thirteen._child.visible = false

	var puzzle := SheetPuzzle.new()
	puzzle.name = "Sheets"
	puzzle.id = "c7_p28"
	puzzle.clue = "C7_P28_CLUE"
	puzzle.next_place = Vector3(59.0, DOWN + 0.05, 0.9)
	puzzle.warden = warden
	(get_node("Twelve") as Puzzle).solved.connect(there)
	for i in 12:
		var bed := beds[i]
		puzzle.row.append(bed)
		if i in EMPTY:
			continue
		if Game.is_marked("seen", "c7_curtain_on_%d" % i):
			bed.cover = "curtain"
			bed.show_state()
		bed.gets = func(which: GiantBed, thing: Carryable) -> bool:
			if String(thing.name).begins_with("Sheet") and which.cover == "":  # He may put it back.
				which.cover = "blanket"
				which.show_state()
				puzzle.held.erase(thing)
				thing.queue_free()
				return true
			if not String(thing.name).begins_with("Curtain") or not _can_take_sheets():
				return false
			if which.cover == "curtain":
				return false
			var was := which.cover
			which.cover = "curtain"
			which.show_state()
			Sounds.play(&"hush", -6.0)
			Game.mark("seen", "c7_curtain_on_%d" % i)
			Game.mark("seen", "c7_used_" + String(thing.name))
			thing.queue_free()
			if was == "blanket":  # The two change places in his hands.
				var sheet := _new_sheet(puzzle, which)
				player.set_deferred("carried", sheet)
			puzzle.progress()
			return true
		bed.grabbed = func(which: GiantBed) -> bool:
			if _can_take_sheets() and which.cover == "blanket":
				which.cover = ""
				which.show_state()
				player.carried = _new_sheet(puzzle, which)
				Sounds.play(&"hush", -6.0)
			return true
	# Three curtains hang between the beds, far down the room.
	for i in 3:
		var title := "Curtain%d" % (i + 1)
		var x: float = FIRST + PITCH * [4.5, 6.5, 8.5][i]
		GreyBox.mesh(self, Vector3(1.9, 3.0, 0.05), Vector3(x, 5.0, -5.05), Color(0.12, 0.17, 0.3), 0.5)
		if Game.is_marked("seen", "c7_used_" + title):
			continue
		var curtain := _keep(title, Vector3(x, 3.6, -2.1), Vector3(0.7, 0.35, 0.45), Color(0.6, 0.2, 0.2), 0.3)
		var pulled := Game.is_marked("seen", "c7_pulled_" + title)
		if pulled:
			continue
		curtain.pick_up.call_deferred()
		var cloth := GreyBox.mesh(self, Vector3(0.9, 2.7, 0.12), Vector3(x, 3.4, -2.3), Color(0.55, 0.18, 0.18), 0.12)
		var cord := Usable.new()
		cord.name = "Cord%d" % (i + 1)
		cord.size = Vector3(0.3, 2.0, 1.6)
		cord.position = Vector3(x, 0, -0.5)
		cord.used.connect(func():
			if not _can_take_sheets():
				return
			cord.set_enabled(false)
			cord.visible = false
			cloth.queue_free()
			Sounds.play(&"hush")
			Game.mark("seen", "c7_pulled_" + title)
			curtain.let_go(Vector3(x, 1.3, -0.4), Vector3.ZERO)
			puzzle.progress())
		GreyBox.mesh(cord, Vector3(0.05, 2.0, 0.05), Vector3(0, 1.6, -1.0), Color(0.85, 0.7, 0.4), 0.4)
		add_child(cord)

	# The laundry hole, the pipe and the rope.
	for x: float in [57.0, 60.0]:
		GreyBox.hole_edge(self, x, 0.0, 5.0)
	GreyBox.barrier(self, Vector3(3.0, 0.5, 8), Vector3(58.5, 0.0, -1.3))  # He never falls in.
	for i in 5:
		GreyBox.mesh(self, Vector3(0.05, 0.05, 5.0), Vector3(57.3 + i * 0.6, -0.03, 0), Color(0.25, 0.28, 0.33), 0.15)
	GreyBox.mesh(self, Vector3(0.3, 2.4, 0.3), Vector3(PIPE_X, 1.2, -1.9), Color(0.45, 0.47, 0.5), 0.15)
	var rolls: Array[MeshInstance3D] = []
	for i in 3:
		rolls.append(GreyBox.mesh(self, Vector3(0.6, 0.3, 0.6), Vector3(PIPE_X, 0.5 + i * 0.5, -1.9), Color(0.8, 0.82, 0.88), 0.35))
	var rope := GreyBox.mesh(self, Vector3(0.16, 9.6, 0.16), Vector3(58.5, -4.8, -0.2), Color(0.8, 0.82, 0.88), 0.4)
	puzzle.show_rope = func():
		for i in 3:
			rolls[i].visible = puzzle.hung > i
		rope.visible = puzzle.hung >= 3
	for i in 3:
		puzzle.hung += int(Game.is_marked("seen", "c7_hung_%d" % (i + 1)))
	puzzle.show_rope.call()
	var pipe := Holder.new()
	pipe.name = "Pipe"
	pipe.size = Vector3(1.4, 2.4, 2.2)
	pipe.position = Vector3(PIPE_X, 0, -0.9)
	pipe.accepts = func(thing: Carryable) -> bool:
		if not String(thing.name).begins_with("Sheet") or puzzle.hung >= 3:
			return false
		puzzle.hung += 1
		Sounds.play(&"creak", -8.0)
		puzzle.held.erase(thing)
		puzzle.show_rope.call()
		puzzle.progress()
		thing.queue_free()
		# Saved only when every child is covered and no sheet lies around.
		if puzzle.held.is_empty() and puzzle.row.all(func(bed): return bed.cover != "" or bed.inside != GiantBed.Inside.CHILD):
			for i in puzzle.hung:
				Game.mark("seen", "c7_hung_%d" % (i + 1))
			_save_soon.call_deferred()
		return true
	add_child(pipe)
	pipe.changed.connect(func(): pipe.thing = null)
	var down := Usable.new()
	down.name = "RopeDown"
	down.size = Vector3(1.6, 2.0, 2.6)
	down.position = Vector3(58.5, 0, -0.3)
	down.used.connect(func():
		if puzzle.hung >= 3 and not Game.busy and puzzle.state == Puzzle.State.ACTIVE:
			_climb_down(puzzle))
	add_child(down)
	add_child(puzzle)
	puzzle.start()
	# The small scare: a sleeping child sits up and points behind him.
	add_trigger("c7_scare", FIRST + 10 * PITCH - 1.0, func():
		var child := beds[10]._child
		var tween := child.create_tween()
		tween.tween_property(child, "rotation:z", -1.3, 0.35)
		tween.parallel().tween_property(child, "position:y", 0.9, 0.35)
		var arm := GreyBox.mesh(child, Vector3(0.12, 0.8, 0.12), Vector3(-0.3, 0.7, 0), Color(0.6, 0.52, 0.47), 0.1)
		Sounds.play(&"breath")
		tween.tween_interval(1.4)
		tween.tween_property(child, "rotation:z", 0.0, 0.9)
		tween.parallel().tween_property(child, "position:y", 0.15, 0.9)
		tween.tween_callback(arm.queue_free)).needs = "c7_a17"


func _can_take_sheets() -> bool:
	return Game.is_finished("c7_a17") and not Game.is_finished("c7_p28")


var _sheets_made := 0


func _new_sheet(puzzle: SheetPuzzle, bed: GiantBed) -> Carryable:
	_sheets_made += 1
	var sheet := _keep("Sheet%d" % _sheets_made, bed.position + Vector3(0, 1.0, 0.8), Vector3(0.65, 0.35, 0.45), Color(0.8, 0.82, 0.88), 0.3)
	sheet.pick_up()
	puzzle.held[sheet] = bed
	return sheet


func _climb_down(puzzle: Puzzle) -> void:
	player.hold_still()
	player.global_position = Vector3(58.5, 0.0, 0.0)
	Sounds.play(&"creak", -6.0)
	var tween := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_property(player, "global_position:y", DOWN + 0.6, 3.4)
	await tween.finished
	if is_inside_tree():
		player.let_go()
		puzzle.solve()


# --- Attack 18 -------------------------------------------------------------------------------------

func _clothes() -> void:
	for i in 22:
		var cloth := GreyBox.mesh(self, Vector3(0.9, 0.22, 0.7), Vector3(57.2 + (i * 7 % 16) * 0.95, DOWN + 0.1 + 0.1 * (i % 3), -2.0 + (i % 5) * 0.55),
				[Color(0.5, 0.51, 0.56), Color(0.2, 0.22, 0.3), Color(0.4, 0.38, 0.36)][i % 3], 0.05)
		cloth.rotation.y = i * 0.9
	var suit := Creatures.uniform()
	suit.position = Vector3(68.6, DOWN + 0.05, -1.2)
	suit.scale.y = 0.05
	add_child(suit)
	add_lamp(Vector3(66.0, DOWN + 4.5, -1.0), 1.1, 8.0, Color(0.55, 0.65, 1.0))
	_zone(56.0, 74.0, DOWN, 9.0, 2.4)
	var attack := _attack(18, 66.4, DOWN, "c7_p28", HorrorAttack.From.BEHIND, HorrorAttack.Ending.FALLS, Creatures.zombie(), 2.6)
	attack.warned.connect(func():  # Look at the uniform, not behind you.
		suit.create_tween().tween_property(suit, "scale:y", 1.0, 1.7))
	attack.escaped.connect(func():
		var tween := suit.create_tween()
		tween.tween_property(suit, "scale:y", 0.05, 0.3)
		for i in 5:  # The whole pile begins to move.
			var lump := GreyBox.mesh(self, Vector3(1.4, 0.5, 1.0), Vector3(61.0 + i * 1.6, DOWN - 0.1, -1.0), Color(0.35, 0.36, 0.42), 0.08)
			lump.create_tween().set_loops(6).tween_property(lump, "position:y", DOWN + 0.25, 0.4).from(DOWN - 0.1))


# --- Puzzle 29 and Attack 19 ---------------------------------------------------------------------------

const TAPS := [80.0, 84.0, 88.0, 92.0]


class SteamPuzzle:
	extends Puzzle
	var warden: Warden
	var on := [false, false, false, false]
	var steam: Array[MeshInstance3D] = []
	var letters: Array[Label3D] = []
	var lock: WheelLock
	var door: PowerDoor
	var _drip := 0.0

	func running() -> int:
		return on.count(true)

	func turn(tap: int) -> void:
		on[tap] = not on[tap]
		Sounds.play(&"creak", -10.0)
		progress()

	func _physics_process(delta: float) -> void:
		super(delta)
		for i in 4:
			var strong := 1.0 if on[i] else 0.0
			var thick := 0.4 if running() < 4 else 0.95
			steam[i].material_override.albedo_color.a = move_toward(steam[i].material_override.albedo_color.a, strong * thick, 0.5 * delta)
			var clear := strong if running() <= 2 else 0.0
			letters[i].modulate.a = move_toward(letters[i].modulate.a, clear, 0.6 * delta)
			letters[i].outline_modulate.a = letters[i].modulate.a
		_drip -= delta
		if running() > 0 and _drip <= 0.0:
			_drip = 1.2
			Sounds.play(&"hush", -8.0)
		if state != State.ACTIVE or not Game.is_finished("c7_a18") or Game.chapter == null or Game.busy or Loader.busy:
			return
		if warden.away and Game.chapter.player.global_position.x > 75.0:
			warden.position.y = Game.chapter.DOWN
			warden.only_ears = true
			warden.is_noisy = func(): return running() > 0
			warden.at_stop = func(_stop): return 1.5
			if not warden.finished.is_connected(_again):
				warden.finished.connect(_again)
			_again()

	func _again() -> void:
		if state == State.ACTIVE and Game.is_finished("c7_a18"):
			warden.walk([103.0, 76.0, 103.0] as Array[float], 2.8)

	func open() -> void:
		warden.leave()
		await Game.chapter.story.whisper("C7_NILA")
		if is_inside_tree():
			solve()

	func _show_solved() -> void:
		warden.leave()
		warden.only_ears = false
		on = [false, false, false, false]
		lock.show_open()
		door.open_now()


func _washroom() -> void:
	var puzzle := SteamPuzzle.new()
	puzzle.name = "Steam"
	puzzle.id = "c7_p29"
	puzzle.clue = "C7_P29_CLUE"
	puzzle.next_place = Vector3(90.0, DOWN + 0.05, 0.9)
	puzzle.warden = warden
	# The long mirror. The Warden walks in front of it, and Aran looks past him.
	GreyBox.mesh(self, Vector3(17.5, 3.0, 0.06), Vector3(86.0, DOWN + 4.4, -5.05), Color(0.26, 0.34, 0.4), 0.25)
	for i in 4:
		var x: float = TAPS[i]
		var cloud := GreyBox.mesh(self, Vector3(3.8, 3.0, 0.05), Vector3(x, DOWN + 4.4, -5.0), Color(0.75, 0.8, 0.85, 0.0))
		(cloud.material_override as StandardMaterial3D).transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		(cloud.material_override as StandardMaterial3D).shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		puzzle.steam.append(cloud)
		var letter := Label3D.new()
		letter.text = "NILA"[i]
		letter.font_size = 400
		letter.pixel_size = 0.0055
		letter.position = Vector3(x, DOWN + 4.4, -4.9)
		letter.modulate = Color(0.06, 0.1, 0.14, 0.0)
		letter.outline_modulate = Color(0.95, 0.97, 1.0, 0.0)
		letter.outline_size = 24
		add_child(letter)
		puzzle.letters.append(letter)
		GreyBox.mesh(self, Vector3(1.5, 0.9, 0.8), Vector3(x, DOWN + 0.45, -2.1), Color(0.6, 0.63, 0.67), 0.05)
		var tap := Usable.new()
		tap.name = "Tap%d" % (i + 1)
		tap.size = Vector3(1.2, 1.8, 1.8)
		tap.position = Vector3(x, DOWN, -0.9)
		tap.used.connect(puzzle.turn.bind(i))
		add_child(tap)
		GreyBox.mesh(self, Vector3(0.14, 0.6, 0.14), Vector3(x, DOWN + 1.2, -2.0), Color(0.9, 0.3, 0.2), 0.6)
	puzzle.lock = WheelLock.new()
	puzzle.lock.name = "NameLock"
	puzzle.lock.answer = "NILA"
	puzzle.lock.signs = "AEILNRSTV"
	puzzle.lock.position = Vector3(97.0, DOWN + 1.3, -1.9)
	puzzle.lock.turned.connect(puzzle.progress)
	puzzle.lock.opened.connect(puzzle.open)
	add_child(puzzle.lock)
	puzzle.door = PowerDoor.new()
	puzzle.door.name = "WashDoor"
	puzzle.door.position = Vector3(100.2, DOWN, 0)
	add_child(puzzle.door)
	add_child(puzzle)
	puzzle.start()
	_zone(75.0, 100.0, DOWN, 12.5, 3.4)
	add_lamp(Vector3(83.0, DOWN + 6.5, -2.0), 0.9, 8.0, Color(0.6, 0.75, 1.0))
	add_lamp(Vector3(95.5, DOWN + 4.5, -0.6), 1.0, 6.0)

	var words := Label3D.new()
	words.text = "C7_BEHIND"
	words.font_size = 230
	words.pixel_size = 0.006
	words.position = Vector3(95.2, DOWN + 4.6, -4.8)
	words.modulate = Color(0.95, 0.97, 1.0)
	words.visible = false
	add_child(words)
	var attack := _attack(19, 95.0, DOWN, "c7_p29", HorrorAttack.From.AWAY, HorrorAttack.Ending.DISAPPEARS, Creatures.ghost_girl(), 3.2)
	attack.warned.connect(func():  # One letter after the other, and nobody writes them.
		var all := tr("C7_BEHIND")
		words.text = ""
		words.visible = true
		for i in all.length():
			await get_tree().create_timer(0.14, false).timeout
			if not is_inside_tree():
				return
			words.text = all.left(i + 1)
			Sounds.play(&"tick", -16.0))
	attack.escaped.connect(func(): words.visible = false)


# --- Puzzle 30 --------------------------------------------------------------------------------------------

const NAMES := ["NILA", "RAVI", "LEELA", "SAM"]
const THINGS := {"NILA": "DrawingBook", "RAVI": "Football", "LEELA": "Flute", "SAM": "Glasses"}
const LOCKER_X := [122.2, 124.4, 131.0, 133.2]


class LockerPuzzle:
	extends Puzzle
	var warden: Warden
	var open := [false, false, false, false]
	var doors: Array[Node3D] = []
	var exit: PowerDoor

	func _physics_process(delta: float) -> void:
		super(delta)
		if state != State.ACTIVE or not Game.is_finished("c7_a19") or Game.chapter == null or Game.busy or Loader.busy:
			return
		if warden.away and Game.chapter.player.global_position.x > 102.5:
			warden.position.y = Game.chapter.DOWN
			warden.only_ears = false
			warden.at_stop = func(_stop): return 3.0
			if not warden.finished.is_connected(_again):
				warden.finished.connect(_again)
			_again()

	func _again() -> void:
		if state == State.ACTIVE and Game.is_finished("c7_a19"):
			warden.walk([139.0, 106.0, 139.0] as Array[float], 3.2)

	func give(number: int) -> void:
		open[number] = true
		progress()
		doors[number].rotation.y = -1.9
		if not open.has(false):
			solve()

	func _show_solved() -> void:
		warden.leave()
		open = [true, true, true, true]
		for door in doors:
			door.rotation.y = -1.9
		exit.open_now()


func _four_lockers() -> void:
	var puzzle := LockerPuzzle.new()
	puzzle.name = "Lockers"
	puzzle.id = "c7_p30"
	puzzle.clue = "C7_P30_CLUE"
	puzzle.next_place = Vector3(130.0, DOWN + 0.05, 0.9)
	puzzle.warden = warden
	# Four beds. Each one tells who sleeps in it.
	for i in 4:
		var x := 109.0 + i * PITCH
		var bed := _bed(x, DOWN)
		bed.inside = GiantBed.Inside.PILLOWS
		bed.show_state()
		bed.grabbed = func(_which): return true
		var clue := Node3D.new()
		clue.position = Vector3(x, DOWN + 1.35, -0.42)
		add_child(clue)
		match ["RAVI", "NILA", "SAM", "LEELA"][i]:
			"RAVI":  # Mud on the sheet.
				for k in 5:
					GreyBox.mesh(clue, Vector3(0.34, 0.22, 0.03), Vector3(-0.8 + k * 0.4, 0.75 + 0.14 * (k % 2), 0), Color(0.36, 0.2, 0.08), 0.35)
			"NILA":  # Colour marks and paper birds.
				for k in 5:
					GreyBox.mesh(clue, Vector3(0.18, 0.18, 0.03), Vector3(-0.8 + k * 0.4, 0.78, 0), [Color.RED, Color.DODGER_BLUE, Color.GOLD, Color.LIME_GREEN, Color.HOT_PINK][k], 0.5)
				for k in 2:
					var bird := GreyBox.mesh(clue, Vector3(0.5, 0.06, 0.2), Vector3(-0.5 + k, 1.9 + k * 0.3, 0), Color(0.95, 0.95, 0.9), 0.5)
					bird.rotation.z = 0.35
			"SAM":  # A book very close to the pillow.
				var book := GreyBox.mesh(clue, Vector3(0.5, 0.6, 0.1), Vector3(-0.62, 1.35, -0.3), Color(0.3, 0.5, 0.75), 0.5)
				GreyBox.mesh(book, Vector3(0.36, 0.05, 0.03), Vector3(0, 0.1, 0.06), Color(0.9, 0.9, 0.8), 0.5)
			"LEELA":  # Music paper.
				var paper := GreyBox.mesh(clue, Vector3(1.0, 0.62, 0.03), Vector3(0.1, 0.72, 0), Color(0.92, 0.9, 0.8), 0.3)
				for k in 4:
					GreyBox.mesh(paper, Vector3(0.9, 0.02, 0.02), Vector3(0, -0.2 + k * 0.13, 0.02), Color(0.1, 0.1, 0.1))
				for k in 4:
					GreyBox.mesh(paper, Vector3(0.09, 0.09, 0.03), Vector3(-0.3 + k * 0.2, -0.1 + 0.1 * (k % 3), 0.02), Color(0.05, 0.05, 0.05))
	var spare := _bed(127.7, DOWN)  # An old bed between the lockers, to hide under.
	spare.name = "SpareBed"
	spare.inside = GiantBed.Inside.PILLOWS
	spare.show_state()
	spare.grabbed = func(_which): return true
	# The box with four things.
	GreyBox.solid(self, Vector3(3.8, 0.3, 1.2), Vector3(104.6, DOWN + 0.3, -1.6), WOOD)
	var looks := {"DrawingBook": [Vector3(0.5, 0.12, 0.4), Color(0.85, 0.4, 0.7)], "Football": [Vector3(0.4, 0.4, 0.4), Color(0.9, 0.9, 0.9)],
			"Flute": [Vector3(0.75, 0.1, 0.1), Color(0.8, 0.7, 0.4)], "Glasses": [Vector3(0.5, 0.14, 0.12), Color(0.5, 0.8, 0.95)]}
	for i in 4:
		var title: String = looks.keys()[i]
		var thing := _keep(title, Vector3(103.2 + i * 0.95, DOWN + 0.6, -1.5), looks[title][0], looks[title][1], 0.6)
		if Game.is_finished("c7_p30"):
			thing.visible = false
	for i in 4:
		var x: float = LOCKER_X[i]
		GreyBox.mesh(self, Vector3(1.7, 3.4, 0.1), Vector3(x, DOWN + 1.7, -2.5), Color(0.2, 0.28, 0.27))
		var hinge := Node3D.new()
		hinge.position = Vector3(x - 0.8, DOWN + 1.7, -1.75)
		GreyBox.mesh(hinge, Vector3(1.6, 3.3, 0.08), Vector3(0.8, 0, 0), Color(0.27, 0.37, 0.35), 0.06)
		add_child(hinge)
		puzzle.doors.append(hinge)
		var label := Label3D.new()
		label.text = "C7_LOCKER_" + NAMES[i]
		label.font_size = 130
		label.pixel_size = 0.0045
		label.position = Vector3(x, DOWN + 3.75, -1.7)
		label.modulate = Color(0.9, 0.87, 0.75)
		add_child(label)
		var place := Holder.new()
		place.name = "Locker_" + NAMES[i]
		place.size = Vector3(1.0, 2.4, 1.8)
		place.position = Vector3(x, DOWN, -1.7)
		place.refuses = func(thing: Carryable) -> bool: return String(thing.name) != THINGS[NAMES[i]]
		place.accepts = func(thing: Carryable) -> bool:
			thing.visible = false
			return true
		place.grabs_nothing = true
		place.changed.connect(func():
			_soft_light(Vector3(x, DOWN + 1.6, -1.6))
			if NAMES[i] == "SAM":
				add_light("c7_sam", Vector3(x, DOWN + 1.1, -0.6))
			puzzle.give(i))
		add_child(place)
	puzzle.exit = PowerDoor.new()
	puzzle.exit.name = "BigDoor"
	puzzle.exit.position = Vector3(139.6, DOWN, 0)
	add_child(puzzle.exit)
	add_child(puzzle)
	puzzle.start()
	_zone(101.0, 139.0, DOWN, 12.5, 3.4)
	add_lamp(Vector3(104.6, DOWN + 3.0, -0.4), 1.4, 5.0)
	add_lamp(Vector3(133.0, DOWN + 5.5, -0.8), 0.7, 6.0, Color(0.5, 0.62, 1.0))


## A soft light flies out and away.
func _soft_light(place: Vector3) -> void:
	var light := GreyBox.mesh(self, Vector3(0.2, 0.2, 0.2), place, Color(1.0, 0.9, 0.65), 2.5)
	Sounds.play(&"solved", -12.0)
	var tween := light.create_tween()
	tween.tween_property(light, "position", place + Vector3(2.5, 4.5, 1.0), 2.2).set_trans(Tween.TRANS_SINE)
	tween.tween_callback(light.queue_free)


# --- Attack 20 and Puzzle 31 ----------------------------------------------------------------------------------

class ShoePuzzle:
	extends Puzzle
	enum Step { WAITING, COMING, AT_BED, LIFTING, LOWERING, FALLING, DOWN }
	const LOOK := 4.8
	const OPEN_FLOOR := 156.0
	var warden: Warden
	var row: Array[GiantBed] = []
	var laces: Array[Usable] = []
	var legs: Array[Usable] = []
	var lines: Array[MeshInstance3D] = []
	var tied := [false, false]
	var holding := -1
	var step := Step.WAITING
	var bed: GiantBed
	var time := 3.0
	var exposed := 0.0
	var hand: StaticBody3D
	var exit: PowerDoor

	func running() -> bool:
		return state == State.ACTIVE and Game.is_finished("c7_a20") and Game.chapter != null and not Game.busy and not Loader.busy

	func bed_over(player: Player) -> GiantBed:
		for other in row:
			if other.is_over(player.global_position) or (other == bed and step == Step.LIFTING and absf(player.global_position.x - other.global_position.x) < 1.3):
				return other
		return null

	func take_lace(side: int) -> void:
		if holding == -1 and not tied[side] and running():
			holding = side
			Sounds.play(&"hush", -6.0)
			progress()

	func tie(leg: Usable) -> void:
		if holding == -1:
			return
		tied[holding] = true
		lines[holding].set_meta("end", leg.global_position + Vector3(0, 0.3, -0.2))
		holding = -1
		Sounds.play(&"creak", -4.0)
		progress()

	func _physics_process(delta: float) -> void:
		super(delta)
		if not running():
			return
		var player := Game.chapter.player
		_draw_laces(player)
		time -= delta
		match step:
			Step.WAITING:
				warden.blind = true
				if time <= 0.0:
					warden.away = false
					warden.visible = true
					warden.global_position = Vector3(130.0, Game.chapter.DOWN, Game.chapter.LANE)
					warden.reset_physics_interpolation()
					warden.speed = 6.5
					warden.roar()
					step = Step.COMING
				return
			Step.COMING:
				var under := bed_over(player)
				bed = under if under else null
				if tied == [true, true] and under == null and player.global_position.x > OPEN_FLOOR:
					_fall()
					return
				var goal := bed.global_position.x if bed else minf(player.global_position.x, 153.0)
				warden.speed = 5.0 if bed else 6.5
				if warden.step_to(goal, delta) and bed:
					step = Step.AT_BED
					time = LOOK
					Sounds.play(&"breath", -4.0)
			Step.AT_BED:
				if bed_over(player) != bed:
					step = Step.COMING
				elif time <= 1.0 and fmod(time, 0.25) < delta:
					bed.lift = 0.12 if bed.lift < 0.05 else 0.0  # It shakes before he lifts it.
				if time <= 0.0:
					step = Step.LIFTING
					time = 2.4
					Sounds.play(&"creak", 2.0)
			Step.LIFTING:
				bed.lift = move_toward(bed.lift, 3.0, 5.0 * delta)
				if time <= 0.0:
					step = Step.LOWERING
			Step.LOWERING:
				bed.lift = move_toward(bed.lift, 0.0, 5.0 * delta)
				if bed.lift <= 0.0:
					Sounds.play(&"thump")
					step = Step.COMING
			Step.FALLING, Step.DOWN:
				if player.global_position.x > 168.5:
					solve()
				return
		if step != Step.LIFTING and step != Step.LOWERING:
			for other in row:
				if other != bed:
					other.lift = 0.0
		# He catches what he sees, but only near him, and never in one blink.
		var open := bed_over(player) == null or (step == Step.LIFTING and bed_over(player) == bed and bed.lift > 1.0)
		var gap := absf(player.global_position.x - warden.global_position.x)
		var danger := open and gap < 3.0 and player.danger == 0.0 and player.control and not (tied == [true, true] and player.global_position.x > 153.5)
		exposed = exposed + delta if danger else maxf(0.0, exposed - 2.0 * delta)
		if exposed > 0.75:
			exposed = 0.0
			warden.roar()
			Game.caught()

	func _draw_laces(player: Player) -> void:
		for side in 2:
			var start := warden.global_position + Vector3(0.7 * (side * 2 - 1), 0.12, 1.0)
			var end := start + Vector3(0.25 * (side * 2 - 1), 0.0, 1.1)
			if holding == side:
				end = player.global_position + Vector3(0, 0.8, 0)
			elif tied[side]:
				end = lines[side].get_meta("end")
			elif step in [Step.AT_BED, Step.LIFTING, Step.LOWERING]:
				laces[side].global_position = Vector3(end.x, start.y - 0.1, end.z)
			laces[side].set_enabled(holding == -1 and not tied[side] and step == Step.AT_BED)
			lines[side].visible = warden.visible
			var middle := (start + end) * 0.5
			lines[side].global_position = middle
			lines[side].scale = Vector3(1, 1, maxf(0.1, start.distance_to(end)))
			if start.distance_to(end) > 0.05:
				lines[side].look_at(end, Vector3.UP)
		for leg in legs:
			leg.set_enabled(holding != -1)

	## Both laces are tight. He jumps forward, and the whole room shakes.
	func _fall() -> void:
		step = Step.FALLING
		warden.roar()
		exit.powered = true
		var tween := warden.create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
		tween.tween_property(warden, "global_position:x", 152.5, 0.5)
		tween.tween_property(warden, "rotation:z", -PI * 0.5, 0.7).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
		tween.parallel().tween_property(warden, "global_position:y", warden.global_position.y + 0.8, 0.7)
		tween.tween_callback(func():
			Sounds.play(&"thump", 6.0)
			Sounds.play(&"step", 6.0)
			step = Step.DOWN
			hand.visible = true
			if absf(Game.chapter.player.global_position.x - hand.global_position.x) > 1.4:
				hand.collision_layer = Layers.WORLD
			var shake: Tween = Game.chapter.create_tween()
			for i in 10:
				shake.tween_property(Game.chapter.camera, "v_offset", 0.14 if i % 2 else -0.14, 0.05)
			shake.tween_property(Game.chapter.camera, "v_offset", 0.0, 0.05))

	func _show_solved() -> void:
		exit.open_now()
		warden.leave()


func _shoes() -> void:
	# The fifth locker has no name.
	var fifth := GreyBox.mesh(self, Vector3(1.8, 3.5, 0.8), Vector3(136.6, DOWN + 1.75, -2.1), Color(0.13, 0.15, 0.16), 0.03)
	var attack := _attack(20, 135.8, DOWN, "c7_p30", HorrorAttack.From.AWAY, HorrorAttack.Ending.RUNS_AWAY, Creatures.scratcher(), 2.6)
	attack.warned.connect(func():  # Three soft knocks.
		for i in 3:
			await get_tree().create_timer(0.5, false).timeout
			if not is_inside_tree():
				return
			Sounds.play(&"thump", -10.0)
			fifth.create_tween().tween_property(fifth, "position:x", 136.6, 0.12).from(136.68))
	attack.screamed.connect(func(): fifth.visible = false)

	var puzzle := ShoePuzzle.new()
	puzzle.name = "Shoes"
	puzzle.id = "c7_p31"
	puzzle.clue = "C7_P31_CLUE"
	puzzle.next_place = Vector3(171.0, DOWN + 0.05, 0.6)
	puzzle.warden = warden
	for i in 3:
		var bed := _bed(143.4 + i * 4.2, DOWN)
		bed.name = "ChaseBed%d" % (i + 1)
		bed.inside = GiantBed.Inside.PILLOWS
		bed.show_state()
		bed.grabbed = func(_which): return true
		bed.get_child(bed.get_child_count() - 1).set("collision_layer", 0)  # Nothing to use in these beds.
		puzzle.row.append(bed)
		for side: float in [-1.0, 1.0]:
			var leg := Usable.new()
			leg.name = "Leg%d%s" % [i + 1, "L" if side < 0.0 else "R"]
			leg.size = Vector3(0.5, 1.6, 1.4)
			leg.enabled = false
			leg.position = Vector3(bed.position.x + side * 1.12, DOWN, -1.3)
			leg.used.connect(puzzle.tie.bind(leg))
			add_child(leg)
			puzzle.legs.append(leg)
	for side in 2:
		var lace := Usable.new()
		lace.name = "Lace%d" % (side + 1)
		lace.size = Vector3(0.6, 0.8, 0.8)
		lace.enabled = false
		lace.position = Vector3(0, DOWN - 5.0, 0)
		lace.used.connect(puzzle.take_lace.bind(side))
		add_child(lace)
		puzzle.laces.append(lace)
		var line := GreyBox.mesh(self, Vector3(0.09, 0.05, 1.0), Vector3(0, DOWN - 5.0, 0), Color(0.95, 0.9, 0.75), 1.0)
		line.visible = false
		puzzle.lines.append(line)
	puzzle.hand = GreyBox.solid(self, Vector3(1.6, 0.85, 4.6), Vector3(162.0, DOWN + 0.85, 0), Color(0.5, 0.43, 0.38))
	puzzle.hand.visible = false
	puzzle.hand.collision_layer = 0
	puzzle.exit = PowerDoor.new()
	puzzle.exit.name = "LastDoor"
	puzzle.exit.position = Vector3(167.0, DOWN, 0)
	add_child(puzzle.exit)
	add_child(puzzle)
	puzzle.start()
	_zone(139.0, 168.0, DOWN, 13.0, 3.4)
	add_lamp(Vector3(161.0, DOWN + 5.5, 0.0), 1.0, 8.0, Color(0.5, 0.62, 1.0))
	add_lamp(Vector3(172.0, DOWN + 4.0, 0.0), 1.2, 6.0)
	var scene := add_trigger("c7_scene_11_start", 171.0, _scene_11, Vector3(5, 7, 8))
	scene.position.y = DOWN
	scene.needs = "c7_p31"


# --- Scene 11 ----------------------------------------------------------------------------------------------------

func _scene_11() -> void:
	var bird := GreyBox.mesh(self, Vector3(0.4, 0.05, 0.2), player.global_position + Vector3(0.45, 4.5, 0.3), Color(0.97, 0.96, 0.9), 0.8)
	bird.rotation.z = 0.3
	await story.play("c7_scene_11", [
		{"close": 0.9},
		{"do": func():
			player.facing = 1.0
			bird.create_tween().tween_property(bird, "position:y", player.global_position.y + 1.05, 2.4).set_trans(Tween.TRANS_SINE)},
		{"wait": 2.6},
		{"do": func(): player.model.act = &"look"},  # The bird is in two hands.
		{"feel": &"happy"},
		{"tv": 0.55, "clarity": 0.85, "time": 2.6, "picture": Memories.nila()},
		{"say": "C7_S11_DRAWING", "by": &"aran"},
		{"tv": 0.45, "clarity": 0.9, "time": 2.0, "picture": Memories.nila()},
		{"say": "C7_S11_NILA", "by": &"nila", "pause": 0.6},
		{"feel": &"fear"},
		{"wait": 1.6},
		{"memory": 60.0},
		{"feel": &"sad", "tears": true},
		{"wait": 2.0},
		{"say": "C7_S11_ARAN", "by": &"aran"},
		{"feel": &"angry"},
		{"wait": 1.8},
	])
	if is_inside_tree():
		await Hud.fade_to_dark(1.4)
		Game.finish_chapter()
