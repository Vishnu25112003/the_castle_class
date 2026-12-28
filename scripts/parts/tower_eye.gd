class_name TowerEye
extends Node3D
## The Watcher looks into the tower from outside. It comes, looks and leaves.
## It sees an open lamp in his hands, and it sees him move. It cannot see
## what is behind a pillar, but the pillars are low: a lamp must stand on the floor.

enum State { AWAY, COMING, LOOKING }

const COMING := 1.5
const LOOKING := 3.4
const LONG := 11.0
const SEEN := 0.5
const WIDE := 1.25

@export var from_x := 0.0
@export var to_x := 30.0
## Between these places it looks much longer, once.
@export var middle := Vector2(INF, INF)

var active := false:
	set(value):
		active = value
		visible = value
		if not value:
			_enter(State.AWAY)
var state := State.AWAY
var pillars: Array[float] = []
var lamp: HandLamp
var away_seconds := 7.0
var long_done := false

var _time := 0.0
var _look := LOOKING
var _seen := 0.0
var _body := Creatures.watcher()
var _pool := SpotLight3D.new()


func _ready() -> void:
	_body.rotation.y = PI * 0.5  # The eye looks along -x. Now it looks at us.
	_body.position.y = 17.0  # Away means high above the windows.
	add_child(_body)
	_pool.light_color = Color(0.85, 0.92, 1.0)
	_pool.light_energy = 5.0
	_pool.spot_range = 22.0
	_pool.spot_angle = 34.0
	_pool.spot_attenuation = 0.4
	_pool.position = Vector3(0, 5.5, 5.0)
	_pool.rotation.x = -PI * 0.36
	add_child(_pool)
	_enter(State.AWAY)
	visible = active


func _enter(next: State) -> void:
	state = next
	_time = 0.0
	_seen = 0.0
	_pool.visible = next == State.LOOKING


## Comes now, and looks for so many seconds.
func look(seconds: float) -> void:
	_look = seconds
	if state != State.LOOKING:
		Sounds.play(&"tick")
		_enter(State.COMING)


func is_behind(x: float, extra := 0.0) -> bool:
	return pillars.any(func(pillar): return absf(pillar - x) < WIDE + extra)


func sees(player: Player) -> bool:
	if not player.control or player.danger != 0.0 or Sounds.silent or player.is_waking() or player.state == Player.State.JUMP_BACK:
		return false
	var x := player.global_position.x
	if x < from_x or x > to_x:
		return false
	if lamp and is_instance_valid(lamp) and lamp.is_open() and (lamp.is_held() or not is_behind(lamp.global_position.x)):
		return true
	var moving := Vector2(player.velocity.x, player.velocity.z).length() > 0.5
	return (moving or player.torch.is_on) and not is_behind(x)


func _physics_process(delta: float) -> void:
	if not active or Game.chapter == null or Game.busy or Loader.busy or Game.chapter.story.playing:
		return
	var player := Game.chapter.player
	_time += delta
	var x := clampf(player.global_position.x, from_x, to_x)
	global_position.x = lerpf(global_position.x, x, 1.0 - exp(-3.0 * delta))
	_body.position.y = lerpf(_body.position.y, 17.0 if state == State.AWAY else 2.6, 1.0 - exp(-4.0 * delta))
	match state:
		State.AWAY:
			if not long_done and player.global_position.x > middle.x and player.global_position.x < middle.y:
				long_done = true
				look(LONG)
			elif _time > away_seconds and player.global_position.x > from_x:
				look(LOOKING)
		State.COMING:
			if fmod(_time, 0.5) < delta:
				Sounds.play(&"tick", -3.0)
			if _time > COMING:
				_enter(State.LOOKING)
		State.LOOKING:
			_seen = _seen + delta if sees(player) else 0.0
			if _seen > SEEN:
				_seen = 0.0
				Game.caught()
			elif _time > _look:
				_enter(State.AWAY)
