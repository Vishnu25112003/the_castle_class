class_name KaelFight
extends Puzzle
## The first fight. Mr. Kael sends waves of TV noise through the whole room.
## Pillars and mirrors stop them, and a mirror in front of him sends one back.
## 1: he is alone. 2: two copies, and only he has a moving shadow. 3: darkness.

enum Wave { NONE, RISING, MOVING }

const SLOTS := [114.0, 120.5, 127.0]
const PILLARS := [111.0, 117.25, 123.75, 130.0]
const FROM_X := 107.5
const TO_X := 134.0
const EVERY := [6.5, 5.6, 6.0]
const RISING := 1.8
const TRAVEL := 0.8
const STAY := 4  ## Waves before he changes his place.
const BACK := -2.3
const FRONT := 2.6

var mirrors: Array[PushBlock] = []
var lamps: Array[Light3D] = []
var hits := 0
var place := 1  ## The slot where the real one stands.
var wave := Wave.NONE

var _time := 0.0
var _count := 0
var _figures: Array[Node3D] = []
var _shadows: Array[Node3D] = []
var _pale: Array[MeshInstance3D] = []  ## Lit walls, so a shadow is easy to see.
var _pieces: Array[MeshInstance3D] = []
var _ending := false


func _ready() -> void:
	for i in 3:
		var man := Creatures.kael()
		man.position = Vector3(SLOTS[i], 2.4, BACK + 0.35)
		add_child(man)
		_figures.append(man)
		for part in man.find_children("*", "MeshInstance3D", true, false):
			part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF  # Only our own shadow counts.
		var pale := GreyBox.mesh(self, Vector3(3.4, 3.3, 0.02), Vector3(SLOTS[i], 4.0, BACK - 0.17), Color(0.36, 0.35, 0.38), 0.45)
		_pale.append(pale)
		var shadow := Node3D.new()
		GreyBox.mesh(shadow, Vector3(0.9, 2.1, 0.02), Vector3(0, 1.2, 0), Color(0.0, 0.0, 0.0))
		GreyBox.mesh(shadow, Vector3(0.45, 0.5, 0.02), Vector3(0, 2.45, 0), Color(0.0, 0.0, 0.0))
		shadow.position = Vector3(SLOTS[i] + 0.75, 2.4, BACK - 0.13)
		add_child(shadow)
		_shadows.append(shadow)
	for i in 34:
		var piece := GreyBox.mesh(self, Vector3(0.72, 2.6, 0.12), Vector3(FROM_X + 0.4 + i * 0.78, 1.3, BACK),
				Color(0.75, 0.8, 0.85, 0.55), 0.7)
		piece.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		piece.visible = false
		_pieces.append(piece)
	_show()


func begin() -> void:
	hits = 0
	for i in 2:
		hits += int(Game.is_marked("seen", "c8_hit_%d" % (i + 1)))
	start()
	_time = 0.0
	_move()


## He never appears in the same place twice.
func _move() -> void:
	_count = 0
	place = (place + 1 + randi() % 2) % 3
	_show()


func _show() -> void:
	for lamp in lamps:  # He turns off all the lights.
		lamp.visible = hits != 2 or state != State.ACTIVE
	for i in 3:
		_pale[i].visible = hits != 2 or state != State.ACTIVE
		_figures[i].visible = state != State.SOLVED and (hits == 1 or (hits != 2 and i == place)) and state == State.ACTIVE
		_shadows[i].visible = _figures[i].visible and i == place


func shelters(x: float) -> bool:
	return PILLARS.any(func(pillar): return absf(pillar - x) < 0.85) \
			or mirrors.any(func(mirror): return is_instance_valid(mirror) and absf(mirror.global_position.x - x) < 1.5)


func mirror_at(slot: int) -> PushBlock:
	for mirror in mirrors:
		if is_instance_valid(mirror) and absf(mirror.global_position.x - SLOTS[slot]) < 0.85:
			return mirror
	return null


func _physics_process(delta: float) -> void:
	super(delta)
	if state != State.ACTIVE or _ending or Game.chapter == null or Game.busy or Loader.busy or Game.chapter.story.playing:
		return
	var player := Game.chapter.player
	_time += delta
	for i in 3:  # Copies stand still. Only the real shadow moves.
		_shadows[i].rotation.z = 0.22 * sin(Time.get_ticks_msec() * 0.0026)
	if hits == 2:
		var near := absf(player.global_position.x - SLOTS[place])
		if near < 8.0:
			player.watch.strength = maxf(player.watch.strength, 1.0 - 0.95 * near / 8.0)
	match wave:
		Wave.NONE:
			if _time > EVERY[hits] - RISING - TRAVEL:
				_time = 0.0
				wave = Wave.RISING
				Sounds.play(&"buzz")
				for man in _figures:
					man.create_tween().tween_property(man, "position:y", 2.9, RISING)
		Wave.RISING:
			if fmod(_time, 0.45) < delta:
				Sounds.play(&"buzz", -6.0 + 5.0 * _time / RISING)
			if _time > RISING:
				_time = 0.0
				wave = Wave.MOVING
				Sounds.play(&"hush", 2.0)
		Wave.MOVING:
			_travel(player)


func _travel(player: Player) -> void:
	var z := lerpf(BACK, FRONT, _time / TRAVEL)
	for piece in _pieces:
		var stopped := shelters(piece.global_position.x)
		piece.visible = true
		piece.position.z = minf(z, -0.9) if stopped else z
	var x := player.global_position.x
	if x > FROM_X and x < TO_X and z >= player.global_position.z and z < player.global_position.z + 0.6 and not shelters(x):
		_calm()
		Game.caught()
		return
	if _time < TRAVEL:
		return
	_calm()
	_count += 1
	for slot in 3:
		if not (slot == place or hits == 1):
			continue
		var mirror := mirror_at(slot)
		if mirror == null:
			continue
		progress()
		if slot == place:
			_hit(mirror)
		else:  # Only a copy. It breaks into grey dots, and they change places.
			Sounds.play(&"laugh")
			_dots(_figures[slot].global_position)
			_move()
		return
	if _count >= STAY:
		_move()


func _calm() -> void:
	wave = Wave.NONE
	_time = 0.0
	for piece in _pieces:
		piece.visible = false
	for man in _figures:
		man.position.y = 2.4


func _dots(at: Vector3) -> void:
	for i in 26:
		var dot := GreyBox.mesh(self, Vector3.ONE * 0.09, Vector3.ZERO, Color(0.7, 0.72, 0.75), 0.8)
		dot.global_position = at + Vector3(randf_range(-0.4, 0.4), randf_range(0.1, 2.3), 0.2)
		var tween := dot.create_tween()
		tween.tween_property(dot, "global_position", dot.global_position + Vector3(randf_range(-1, 1), randf_range(0.2, 1.6), 0.4), 0.9)
		tween.parallel().tween_property(dot, "scale", Vector3.ONE * 0.05, 0.9)
		tween.tween_callback(dot.queue_free)


func _hit(mirror: PushBlock) -> void:
	hits += 1
	var man := _figures[place]
	man.visible = true
	Sounds.play(&"scream", -8.0)
	Sounds.play(&"glass")
	if Game.chapter.player.state == Player.State.PUSH:
		Game.chapter.player.let_go_of_block()
	Game.mark("seen", "c8_broken_" + String(mirror.name))
	mirrors.erase(mirror)
	for i in 10:
		var piece := GreyBox.mesh(self, Vector3(0.2, 0.3, 0.03), Vector3.ZERO, Color(0.5, 0.6, 0.72), 0.4)
		piece.global_position = mirror.global_position + Vector3(randf_range(-0.5, 0.5), randf_range(-0.9, 1.0), 0.2)
		var fall := piece.create_tween()
		fall.tween_property(piece, "position:y", 0.05, 0.5)
		fall.tween_interval(1.0)
		fall.tween_callback(piece.queue_free)
	mirror.queue_free()
	if hits == 3:
		_end(man)
		return
	Game.mark("seen", "c8_hit_%d" % hits)
	_move()
	_save.call_deferred()


func _save() -> void:
	await get_tree().physics_frame
	if is_inside_tree() and not Game.busy:
		Game.silent_checkpoint()


## He falls on one knee. Then he becomes grey dots.
func _end(man: Node3D) -> void:
	_ending = true
	Game.chapter.player.control = false
	var tween := man.create_tween()
	tween.tween_property(man, "position:y", 1.7, 0.8)
	tween.parallel().tween_property(man, "rotation:z", 0.25, 0.8)
	tween.tween_interval(1.4)
	await tween.finished
	if not is_inside_tree():
		return
	_dots(man.global_position)
	man.visible = false
	await get_tree().create_timer(1.0, false).timeout
	if is_inside_tree():
		solve()


func _show_solved() -> void:
	hits = 3
	_calm()
	_show()
