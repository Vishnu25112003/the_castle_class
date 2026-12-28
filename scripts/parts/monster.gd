class_name Monster
extends Node3D
## Base of the big monsters: wait, notice, search, chase, catch and return.
## It hears Aran's steps: running is loud, walking is quiet, crouching is silent.
## A ring of light above it grows when it hears him, for players without sound.

signal noticed

enum State { WAITING, SEARCHING, CHASING, RETURNING, BUSY, SCRIPTED }

const SEARCH_SECONDS := 2.6
const FORGET_SECONDS := 2.5

@export var walk_speed := 2.2
@export var chase_speed := 5.2
@export var hears_run := 15.0
@export var hears_walk := 4.5
## How near is too near, even without a sound.
@export var reach := 1.3
@export var from_x := -INF
@export var to_x := INF

var state := State.WAITING
var active := true:
	set(value):
		active = value
		visible = value
var home_x := 0.0
var visual: Node3D
## 0 is calm, and 1 means it knows where he is.
var attention := 0.0
var facing := -1.0

var _time := 0.0
var _heard := Vector3.ZERO
var _since_heard := 10.0
var _step := 0.0
var _sign := Label3D.new()


func _ready() -> void:
	home_x = global_position.x
	if visual:
		add_child(visual)
	_sign.text = "((  ))"
	_sign.font_size = 90
	_sign.pixel_size = 0.004
	_sign.modulate = Color(1, 0.8, 0.4, 0)
	_sign.outline_modulate = Color(0, 0, 0, 0)
	_sign.position.y = 4.0
	add_child(_sign)


func enter(next: State) -> void:
	state = next
	_time = 0.0


## How far away his steps can be heard now.
func loudness(player: Player) -> float:
	if player.hidden or player.crouching or not player.control:
		return 0.0
	var speed := Vector2(player.velocity.x, player.velocity.z).length()
	if speed > 3.3:
		return hears_run
	return hears_walk if speed > 0.6 else 0.0


func _physics_process(delta: float) -> void:
	if not active or Game.chapter == null or Game.busy or Loader.busy:
		return
	_time += delta
	if state == State.SCRIPTED or Game.chapter.story.playing:
		return
	var player := Game.chapter.player
	_listen(player, delta)
	_act(player, delta)
	_sign.modulate.a = attention
	if state != State.BUSY and player.control and not player.hidden and touches(player):
		Game.caught()


func touches(player: Player) -> bool:
	return absf(player.global_position.x - global_position.x) < reach \
			and absf(player.global_position.y - global_position.y) < 2.6


func _listen(player: Player, delta: float) -> void:
	_since_heard += delta
	var loud := loudness(player)
	var gap := player.global_position.distance_to(global_position)
	if state == State.BUSY or loud <= 0.0 or gap > loud:
		attention = maxf(0.0, attention - 0.5 * delta)
		return
	attention = minf(1.0, attention + (2.6 if loud >= hears_run else 1.1) * delta)
	if attention >= 1.0:
		_heard = player.global_position
		_since_heard = 0.0
		if state != State.CHASING:
			if state != State.SEARCHING or loud >= hears_run:
				noticed.emit()
				enter(State.CHASING if loud >= hears_run else State.SEARCHING)


func _act(_player: Player, delta: float) -> void:
	match state:
		State.CHASING:
			walk_to(_heard.x, chase_speed, delta)
			if _since_heard > FORGET_SECONDS:
				enter(State.SEARCHING)
		State.SEARCHING:
			if walk_to(_heard.x, walk_speed, delta) and _since_heard > SEARCH_SECONDS:
				enter(State.RETURNING)
		State.RETURNING:
			if walk_to(home_x, walk_speed, delta):
				enter(State.WAITING)


## Returns true when it is there.
func walk_to(x: float, speed: float, delta: float) -> bool:
	x = clampf(x, from_x, to_x)
	var gap := x - global_position.x
	if absf(gap) < 0.05:
		return true
	facing = signf(gap)
	global_position.x = move_toward(global_position.x, x, speed * delta)
	_step -= speed * delta
	if _step <= 0.0:
		_step = 1.7
		Sounds.play(&"step", -14.0)
	if visual:
		visual.rotation.y = lerp_angle(visual.rotation.y, 0.0 if facing > 0.0 else PI, minf(1.0, 7.0 * delta))
	return false
