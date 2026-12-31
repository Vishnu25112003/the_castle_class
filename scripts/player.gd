class_name Player
extends CharacterBody3D
## Aran. He is thin and clever, not strong: quick feet, small jumps, slow pushing.
## x is left and right, and z is the small depth: minus is away from us.

signal jumped_back(direction: Vector3)
signal fell

enum State { NORMAL, JUMP_BACK, LEDGE, CLIMB, SWING, PUSH, HELD }

const WALK_SPEED := 2.6
const RUN_SPEED := 4.8
const CROUCH_SPEED := 1.3
const HEAVY_SPEED := 1.5
const PUSH_SPEED := 1.3
const CLIMB_SPEED := 1.9
const DEPTH_FACTOR := 0.75
const GROUND_GRIP := 26.0
const AIR_GRIP := 9.0

const GRAVITY := 22.0
const JUMP_HEIGHT := 1.3
const HEAVY_JUMP_HEIGHT := 0.3
const LATE_JUMP := 0.12
const EARLY_JUMP := 0.13

const JUMP_BACK_DISTANCE := 1.8
const JUMP_BACK_TIME := 0.28

const RADIUS := 0.25
const STAND_HEIGHT := 1.6
const CROUCH_HEIGHT := 0.95
const STEP_HEIGHT := 0.36
const LEDGE_MIN := 0.4
const LEDGE_MAX := 1.3
## With a heavy thing he can only climb a low step, and not from a jump.
const HEAVY_LEDGE_MAX := 0.9
const HANG_DROP := 1.65
const FALL_LIMIT := 6.0

## Single abilities can be taken away and given back. Puzzle 42 needs this.
var abilities := {
	&"run": true, &"jump": true, &"push": true, &"carry": true,
	&"climb": true, &"crouch": true, &"jump_back": true, &"torch": true,
}

var state := State.NORMAL
## 1 looks right, and -1 looks left.
var facing := 1.0
var crouching := false
var carried: Carryable
var last_safe_place := Vector3.ZERO
## False during story scenes and checkpoints. Aran still falls, breathes and stands.
var control := true
## While something attacks: 1 when it comes from the right, -1 from the left.
## Jumping back then always goes away from it.
var danger := 0.0
## Seconds left of fast breath and shaking hands after an attack.
var shaking := 0.0
## Inside a locker or another hiding place. Nothing can see him.
var hidden := false
var watch := Watch.new()
var torch := Torch.new()
var model := PlayerModel.new()

var _shape := CapsuleShape3D.new()
var _collider := CollisionShape3D.new()
var _since_floor := 1.0
var _since_jump_pressed := 1.0
var _state_time := 0.0
var _jump_back_speed := Vector3.ZERO
var _ledge_from := Vector3.ZERO
var _ledge_to := Vector3.ZERO
var _ledge_time := 0.4
var _climb: Climbable
var _swing: SwingRope
var _block: PushBlock
var _hold_lock := 0.0


func _ready() -> void:
	add_to_group("player")
	collision_layer = Layers.PLAYER
	collision_mask = Layers.SOLID
	floor_snap_length = 0.2
	_shape.radius = RADIUS
	_collider.shape = _shape
	add_child(_collider)
	_set_height(STAND_HEIGHT)
	add_child(model)
	add_child(torch)
	add_child(watch)
	last_safe_place = global_position


func set_ability(ability: StringName, enabled: bool) -> void:
	assert(abilities.has(ability), "Unknown ability: %s" % ability)
	abilities[ability] = enabled
	if ability == &"torch" and not enabled:
		torch.is_on = false


func _tapped(action: StringName) -> bool:
	return control and Input.is_action_just_pressed(action)


func _held(action: StringName) -> bool:
	return control and Input.is_action_pressed(action)


## Something else moves him now: a locker, a clock hand or a trolley.
func hold_still() -> void:
	if state == State.PUSH:
		_stop_pushing()
	velocity = Vector3.ZERO
	_enter(State.HELD)


func let_go(speed := Vector3.ZERO) -> void:
	hidden = false
	_hold_lock = 0.3  # The same press must not take hold again.
	if state == State.HELD:
		velocity = speed
		_since_jump_pressed = 1.0
		_enter(State.NORMAL)


func shake() -> void:
	shaking = 10.0


func can_jump_back() -> bool:
	return _since_floor < LATE_JUMP and state in [State.NORMAL, State.PUSH]


func hands_busy() -> bool:
	return carried != null or state in [State.CLIMB, State.SWING, State.PUSH, State.LEDGE]


func _physics_process(delta: float) -> void:
	_state_time += delta
	shaking = maxf(0.0, shaking - delta)
	_hold_lock = maxf(0.0, _hold_lock - delta)
	_since_floor = 0.0 if is_on_floor() else _since_floor + delta
	_since_jump_pressed += delta
	if _tapped("jump"):
		_since_jump_pressed = 0.0
	if _tapped("torch") and abilities[&"torch"]:
		torch.is_on = not torch.is_on

	var wish := Vector3(Input.get_axis("move_left", "move_right"), 0.0,
			Input.get_axis("move_away", "move_near") * DEPTH_FACTOR).limit_length(1.0)
	if not control:
		wish = Vector3.ZERO

	if _tapped("jump_back"):
		_try_jump_back(wish)

	match state:
		State.NORMAL: _normal(wish, delta)
		State.JUMP_BACK: _jumping_back(delta)
		State.LEDGE: _climbing_ledge()
		State.CLIMB: _climbing(wish, delta)
		State.SWING: _swinging(wish)
		State.PUSH: _pushing(wish, delta)
		State.HELD: velocity = Vector3.ZERO

	_carry_object()
	_remember_safe_place()
	model.pose(self, delta)
	_hear_steps(delta)
	if control and not Game.busy and not Loader.busy:
		_waking = 0.0 if wish.length() > 0.1 else _waking - delta
	torch.position = Vector3(0.2 * facing, 0.75, 0.25) if hands_busy() \
			else Vector3(0.4 * facing, 0.6 if crouching else 1.05, 0.3)


## After a restart nothing hunts him until he moves, or until this time is over.
var _waking := 2.0


func is_waking() -> bool:
	return _waking > 0.0


## Where the side and the top of the block are that he pushes, seen from his feet.
var block_face := 0.4
var block_top := 1.0
var _stride := 0.0
var _falling := 0.0


func _hear_steps(delta: float) -> void:
	if state != State.NORMAL and state != State.PUSH:
		return
	if not is_on_floor():
		_falling = maxf(_falling, -velocity.y)
		return
	if _falling > 3.0:
		Sounds.foot(_ground(), -3.0)
		_stride = 0.0
	_falling = 0.0
	var speed := Vector2(velocity.x, velocity.z).length()
	_stride += speed * delta
	if _stride > (1.05 if speed > WALK_SPEED + 0.3 else 0.72):
		_stride = 0.0
		Sounds.foot(_ground(), -24.0 if crouching else -9.0 if speed > WALK_SPEED + 0.3 else -14.0)


func _ground() -> StringName:
	if Game.chapter:
		for part in Game.chapter.sand:
			if global_position.x > part.x and global_position.x < part.y:
				return &"sand"
	var under := _ray(global_position + Vector3.UP * 0.2, global_position + Vector3.DOWN * 0.4)
	return under["collider"].get_meta(&"ground", &"stone") if under else &"stone"


# --- Walking, running, crouching and jumping ---------------------------------

func _normal(wish: Vector3, delta: float) -> void:
	_update_crouch(_held("crouch") and abilities[&"crouch"])
	if absf(wish.x) > 0.1:
		facing = signf(wish.x)

	var target := wish * _walking_speed()
	var grip := GROUND_GRIP if is_on_floor() else AIR_GRIP
	var flat := Vector3(velocity.x, 0.0, velocity.z).move_toward(target, grip * delta)
	velocity = Vector3(flat.x, velocity.y - GRAVITY * delta, flat.z)

	if _since_jump_pressed < EARLY_JUMP and _since_floor < LATE_JUMP \
			and abilities[&"jump"] and not crouching:
		var height := HEAVY_JUMP_HEIGHT if carried and carried.heavy else JUMP_HEIGHT
		velocity.y = sqrt(2.0 * GRAVITY * height)
		_since_jump_pressed = EARLY_JUMP
		_since_floor = 1.0
	elif velocity.y > 0.0 and not _held("jump"):
		velocity.y -= GRAVITY * 0.9 * delta  # A short press makes a small jump.

	if _tapped("grab") and _hold_lock <= 0.0:
		if _use_grab():
			return
	if _tapped("throw") and carried:
		_release_carried(true)
	var heavy := carried != null and carried.heavy
	if (_since_jump_pressed < 0.2 if heavy else not is_on_floor()) and _try_ledge(wish):
		return
	if _try_hold(wish):
		return
	if velocity.y <= 0.0:
		_try_step(delta)
	move_and_slide()


func _walking_speed() -> float:
	if carried and carried.heavy:
		return minf(HEAVY_SPEED, CROUCH_SPEED if crouching else HEAVY_SPEED)
	if crouching:
		return CROUCH_SPEED
	if _held("run") and abilities[&"run"]:
		return RUN_SPEED
	return WALK_SPEED


func _update_crouch(wanted: bool) -> void:
	if wanted == crouching:
		return
	if not wanted and not _has_room(global_position, STAND_HEIGHT):
		return
	_set_height(CROUCH_HEIGHT if wanted else STAND_HEIGHT)
	crouching = wanted


func _set_height(height: float) -> void:
	_shape.height = height
	_collider.position.y = height * 0.5


func _has_room(feet: Vector3, height: float) -> bool:
	var shape := CapsuleShape3D.new()
	shape.radius = RADIUS - 0.03
	shape.height = height - 0.08
	return _is_free(shape, feet + Vector3.UP * (height * 0.5 + 0.02))


func _is_free(shape: Shape3D, place: Vector3) -> bool:
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = shape
	query.transform.origin = place
	query.collision_mask = Layers.SOLID
	query.exclude = [get_rid()]
	return get_world_3d().direct_space_state.intersect_shape(query, 1).is_empty()


func _ray(from: Vector3, to: Vector3) -> Dictionary:
	var query := PhysicsRayQueryParameters3D.create(from, to, Layers.SOLID, [get_rid()])
	query.hit_from_inside = true
	return get_world_3d().direct_space_state.intersect_ray(query)


## Walks up low steps without a jump.
func _try_step(delta: float) -> void:
	var motion := Vector3(velocity.x, 0.0, velocity.z) * delta
	if not is_on_floor() or motion.length() < 0.001 or not test_move(global_transform, motion):
		return
	var rise := Vector3.UP * STEP_HEIGHT
	var ahead := motion + motion.normalized() * 0.1
	if test_move(global_transform, rise) or test_move(global_transform.translated(rise), ahead):
		return
	var hit := KinematicCollision3D.new()
	if test_move(global_transform.translated(rise + ahead), -rise, hit) and hit.get_normal().y > 0.7:
		global_position.y += STEP_HEIGHT - hit.get_travel().length() + 0.01


# --- Jumping back --------------------------------------------------------------

## Two steps back at once. Holding away or near makes it a side jump.
func _try_jump_back(wish: Vector3) -> void:
	if not abilities[&"jump_back"] or _since_floor > LATE_JUMP:
		return
	if state == State.PUSH:
		_stop_pushing()
	elif state != State.NORMAL:
		return
	if danger != 0.0:
		facing = danger
	var direction := Vector3(-facing, 0.0, 0.0)
	if absf(wish.z) > 0.3 and absf(wish.z) > absf(wish.x):
		direction = Vector3(0.0, 0.0, signf(wish.z))
	_jump_back_speed = direction * ground_ahead(direction, JUMP_BACK_DISTANCE) / JUMP_BACK_TIME
	_enter(State.JUMP_BACK)
	jumped_back.emit(direction)


func _jumping_back(delta: float) -> void:
	velocity = Vector3(_jump_back_speed.x, velocity.y - GRAVITY * delta, _jump_back_speed.z)
	_try_step(delta)
	move_and_slide()
	if _state_time >= JUMP_BACK_TIME - 0.001:
		velocity = Vector3(0.0, velocity.y, 0.0)
		_enter(State.NORMAL)


## How far Aran can go this way before the floor ends. Never sends him over an edge.
func ground_ahead(direction: Vector3, wanted: float) -> float:
	var step := 0.1
	var safe := 0.0
	while safe < wanted - 0.001:
		var place := global_position + direction * (safe + step + RADIUS) + Vector3.UP * 0.5
		if _ray(place, place + Vector3.DOWN * 1.1).is_empty():
			break
		safe += step
	return minf(safe, wanted)


# --- Ledges, ladders, pipes and ropes ------------------------------------------

func _try_ledge(wish: Vector3) -> bool:
	if not abilities[&"climb"] or wish.length() < 0.3:
		return false
	var heavy := carried != null and carried.heavy
	var highest := HEAVY_LEDGE_MAX if heavy else LEDGE_MAX
	var direction := Vector3(signf(wish.x), 0.0, 0.0) if absf(wish.x) >= absf(wish.z) \
			else Vector3(0.0, 0.0, signf(wish.z))
	var above := global_position + direction * (RADIUS + 0.25) + Vector3.UP * highest
	var hit := _ray(above, above + Vector3.DOWN * (highest - LEDGE_MIN))
	if hit.is_empty() or hit.normal.y < 0.8:
		return false
	var target: Vector3 = hit.position + direction * 0.08
	var head := global_position + Vector3.UP * 0.5
	if not _has_room(target, CROUCH_HEIGHT) \
			or not _ray(head, Vector3(head.x, target.y + CROUCH_HEIGHT, head.z)).is_empty():
		return false
	_move_onto(target)
	return true


func _move_onto(target: Vector3) -> void:
	_ledge_from = global_position
	_ledge_to = target
	_ledge_time = 0.3 + 0.2 * maxf(0.0, target.y - global_position.y)
	velocity = Vector3.ZERO
	_enter(State.LEDGE)


func _climbing_ledge() -> void:
	var part := clampf(_state_time / _ledge_time, 0.0, 1.0)
	var up := smoothstep(0.0, 0.7, part)
	var along := smoothstep(0.55, 1.0, part)
	global_position = Vector3(lerpf(_ledge_from.x, _ledge_to.x, along),
			lerpf(_ledge_from.y, _ledge_to.y + 0.01, up), lerpf(_ledge_from.z, _ledge_to.z, along))
	if part >= 1.0:
		if not _has_room(global_position, STAND_HEIGHT):
			_set_height(CROUCH_HEIGHT)
			crouching = true
		_enter(State.NORMAL)


## Takes a ladder when walking into it, and a swing when jumping at it.
func _try_hold(wish: Vector3) -> bool:
	if _hold_lock > 0.0 or carried or not abilities[&"climb"]:
		return false
	var in_air := not is_on_floor()
	if not in_air and wish.z > -0.3:
		return false
	for thing in _things_near():
		if in_air and thing.has_meta("swing"):
			_take_swing(thing.get_meta("swing"))
			return true
		if thing is Climbable and wish.z < -0.3 \
				and global_position.y < thing.global_position.y + thing.height - 0.5:
			_take_climb(thing)
			return true
	return false


func _take_climb(target: Climbable) -> void:
	_climb = target
	velocity = Vector3.ZERO
	var foot := target.global_position
	global_position = Vector3(foot.x, clampf(global_position.y, foot.y, foot.y + target.height), foot.z + 0.3)
	_enter(State.CLIMB)


func _climbing(wish: Vector3, delta: float) -> void:
	var foot := _climb.global_position.y
	var top := foot + _climb.height - 0.9
	if _tapped("jump"):
		velocity = Vector3(signf(wish.x) * WALK_SPEED if absf(wish.x) > 0.3 else 0.0, 4.5, 0.0)
		_let_go_of_hold()
		return
	global_position.y = clampf(global_position.y - signf(wish.z) * float(absf(wish.z) > 0.2)
			* CLIMB_SPEED * delta, foot, top)
	if wish.z < -0.3 and global_position.y >= top - 0.001:
		var target := _climb.to_global(_climb.top_exit)
		_let_go_of_hold()
		_move_onto(target)
	elif wish.z > 0.3 and global_position.y <= foot + 0.001:
		_let_go_of_hold()


func _take_swing(target: SwingRope) -> void:
	_swing = target
	_swing.occupied = true
	_swing.angular_speed += velocity.x / _swing.length
	_enter(State.SWING)


func _swinging(wish: Vector3) -> void:
	_swing.pump = wish.x
	if absf(wish.x) > 0.1:
		facing = signf(wish.x)
	velocity = _swing.grip_velocity()
	global_position = _swing.grip_position() + Vector3.DOWN * HANG_DROP
	if _tapped("jump"):
		velocity.y += 4.0
		_let_go_of_hold()
	elif _tapped("grab"):
		_let_go_of_hold()


func _let_go_of_hold() -> void:
	if _swing:
		_swing.pump = 0.0
		_swing.occupied = false
	_swing = null
	_climb = null
	_hold_lock = 0.5
	_since_jump_pressed = 1.0
	_since_floor = 1.0
	_enter(State.NORMAL)


# --- Pushing, carrying and throwing ----------------------------------------------

func _things_near() -> Array[Node3D]:
	var reach := CylinderShape3D.new()  # From the floor to above his head.
	reach.radius = 0.75
	reach.height = 2.0
	var query := PhysicsShapeQueryParameters3D.new()
	query.shape = reach
	query.transform.origin = global_position + Vector3(0.0, 0.8, 0.0)  # Also a mat lower than his feet.
	query.collision_mask = Layers.MOVABLE | Layers.TRIGGER
	query.collide_with_areas = true
	query.exclude = [get_rid()]
	var found: Array[Node3D] = []
	for hit in get_world_3d().direct_space_state.intersect_shape(query, 16):
		found.append(hit.collider)
	# The nearest first, so the choice between two things is never a surprise.
	found.sort_custom(func(a: Node3D, b: Node3D):
		return absf(a.global_position.x - global_position.x) < absf(b.global_position.x - global_position.x))
	return found


func _use_grab() -> bool:
	if carried:
		for thing in _things_near():  # A basket or a stand can take it from his hands.
			if thing.has_meta("takes") and thing.get_meta("takes").take(carried, thing):
				carried = null
				return false
		_release_carried(false)
		return false
	if not is_on_floor():
		return false
	var nearest: Carryable
	var block: PushBlock
	for thing in _things_near():
		if thing.has_meta("usable"):
			var usable: Node = thing.get_meta("usable")
			if usable is Holder and usable.thing == null:
				continue  # An empty place must not hide what lies beside it.
			usable.use(self)
			return false
		if thing is Carryable and thing.can_take(self) and (nearest == null or global_position.distance_squared_to(
				thing.global_position) < global_position.distance_squared_to(nearest.global_position)):
			nearest = thing
		elif thing is PushBlock and thing.can_be_held(global_position) \
				and (block == null or thing.global_position.y < block.global_position.y):
			block = thing  # The lowest one, so the choice is never a surprise.
	if nearest and abilities[&"carry"]:
		carried = nearest
		carried.pick_up()
		return false
	if block and abilities[&"push"] and not crouching:
		_block = block
		facing = signf(block.global_position.x - global_position.x)
		add_collision_exception_with(block)
		block.add_collision_exception_with(self)
		velocity = Vector3.ZERO
		var chest := global_position + Vector3.UP * 0.4
		var side := _ray(chest, Vector3(block.global_position.x, chest.y, chest.z))
		block_face = absf(side.position.x - chest.x) if side else 0.4
		var above := global_position + Vector3((block_face + 0.05) * facing, 1.6, 0.0)
		var top := _ray(above, above + Vector3.DOWN * 1.6)
		block_top = top.position.y - global_position.y if top else 0.5
		_enter(State.PUSH)
		return true
	return false


func _pushing(wish: Vector3, delta: float) -> void:
	velocity = Vector3(0.0, velocity.y - GRAVITY * delta, 0.0)
	move_and_slide()
	if not _held("grab") or not abilities[&"push"] \
			or not is_on_floor() or not _block.is_steady():
		_stop_pushing()
		return
	if absf(wish.x) < 0.2:
		_block.turn(wish.z * delta)
		return
	var direction := Vector3(signf(wish.x), 0.0, 0.0)
	var motion := direction * PUSH_SPEED / maxf(_block.weight, 0.1) * delta
	var pulling := direction.x != facing
	var behind := global_position + direction * 0.08 + Vector3.UP * 0.5
	if pulling and _ray(behind, behind + Vector3.DOWN * 1.1).is_empty():
		return  # Never pulls himself over an edge.
	if test_move(global_transform.translated(Vector3.UP * 0.03), motion) or not _block.can_move(motion):
		return
	global_position += motion
	_block.global_position += motion
	velocity.x = motion.x / delta  # Only for the walking animation.


func let_go_of_block() -> void:
	if state == State.PUSH:
		_stop_pushing()


func _stop_pushing() -> void:
	remove_collision_exception_with(_block)
	_block.remove_collision_exception_with(self)
	_block = null
	velocity.x = 0.0
	_enter(State.NORMAL)


func _carry_object() -> void:
	if carried:
		carried.global_position = global_position + Vector3(maxf(0.42, carried.reach + 0.2) * facing, 0.6 if crouching else 0.85, 0.0)
		carried.global_rotation = Vector3.ZERO


func _release_carried(throwing: bool) -> void:
	var shape := SphereShape3D.new()
	shape.radius = carried.reach
	var height := 0.95 if throwing else carried.reach + 0.08
	var place := global_position + Vector3(facing * (RADIUS + carried.reach + 0.1), height, 0.0)
	# Never leave a thing inside a wall, or push it through one.
	if not _is_free(shape, place) or not _ray(global_position + Vector3.UP * height, place).is_empty():
		return
	var speed := Vector3.ZERO
	if throwing:
		speed = Vector3(facing * 5.5, 4.0, 0.0) * (0.5 if carried.heavy else 1.0)
	carried.let_go(place, speed)
	carried = null


# --- Shared ------------------------------------------------------------------------

func _enter(next: State) -> void:
	state = next
	_state_time = 0.0


func state_time() -> float:
	return _state_time


## What he holds on to: a ladder, a rope or a block. Only for his arms and legs.
func held_thing() -> Node3D:
	return _climb if _climb else _swing if _swing else _block


func ledge() -> Vector3:
	return _ledge_to


func ledge_part() -> float:
	return clampf(_state_time / _ledge_time, 0.0, 1.0)


func _remember_safe_place() -> void:
	if state == State.NORMAL and is_on_floor():
		if ground_ahead(Vector3.LEFT, 0.3) >= 0.29 and ground_ahead(Vector3.RIGHT, 0.3) >= 0.29:
			last_safe_place = global_position
	elif state == State.NORMAL and global_position.y < last_safe_place.y - FALL_LIMIT \
			and _ray(global_position, global_position + Vector3.DOWN * 40.0).is_empty():
		fell.emit()
		return_to(last_safe_place)


## Puts Aran somewhere else, and stops whatever he was doing.
func return_to(place: Vector3) -> void:
	if state == State.PUSH:
		_stop_pushing()
	elif state != State.NORMAL:
		hidden = false
		_let_go_of_hold()
	velocity = Vector3.ZERO
	global_position = place
	reset_physics_interpolation()
