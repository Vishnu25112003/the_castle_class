class_name NoiseWaves
extends Node3D
## Mr. Kael's waves of TV noise, as in the first fight. A buzz rises, then the
## wave crosses the room from the back to the front. Pillars stop it.

enum Wave { NONE, RISING, MOVING }

const EVERY := 8.0
const RISING := 1.8
const TRAVEL := 0.8
const BACK := -2.3
const FRONT := 2.6
const PIECES := 28

## From and to: the parts of the room that the waves reach.
var open: Array[Vector2] = []
var shelters: Array[float] = []
var active := false:
	set(value):
		active = value
		if not value:
			_calm()
var wave := Wave.NONE
var time := 0.0

var _pieces: Array[MeshInstance3D] = []


func _ready() -> void:
	for i in PIECES:
		var piece := GreyBox.mesh(self, Vector3(0.72, 2.6, 0.12), Vector3.ZERO, Color(0.75, 0.8, 0.85, 0.55), 0.7)
		piece.material_override.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		piece.visible = false
		_pieces.append(piece)


func reaches(x: float) -> bool:
	return open.any(func(part: Vector2): return x > part.x and x < part.y)


func is_safe(x: float) -> bool:
	return not reaches(x) or shelters.any(func(place: float): return absf(place - x) < 0.95)


func _calm() -> void:
	wave = Wave.NONE
	time = 0.0
	for piece in _pieces:
		piece.visible = false


func _physics_process(delta: float) -> void:
	if not active or Game.chapter == null or Game.busy or Loader.busy or Game.chapter.story.playing:
		return
	var player := Game.chapter.player
	time += delta
	match wave:
		Wave.NONE:
			if time > EVERY - RISING - TRAVEL and reaches(player.global_position.x):
				time = 0.0
				wave = Wave.RISING
		Wave.RISING:
			if fmod(time, 0.45) < delta:
				Sounds.play(&"buzz", -6.0 + 6.0 * time / RISING)
			if time > RISING:
				time = 0.0
				wave = Wave.MOVING
				Sounds.play(&"hush", 2.0)
				for i in PIECES:
					_pieces[i].position.x = player.global_position.x + (i - PIECES * 0.5) * 0.78
		Wave.MOVING:
			_travel(player)


func _travel(player: Player) -> void:
	var z := lerpf(BACK, FRONT, time / TRAVEL)
	for piece in _pieces:
		var x := piece.position.x
		piece.visible = reaches(x)
		piece.position = Vector3(x, 1.3, minf(z, -0.9) if is_safe(x) else z)
	var at := player.global_position
	if player.control and not is_safe(at.x) and z >= at.z and z < at.z + 0.6:
		_calm()
		Game.caught()
	elif time >= TRAVEL:
		_calm()
