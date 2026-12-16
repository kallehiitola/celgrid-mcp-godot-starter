extends CharacterBody2D
## Sky Harbor engineer: walks the wharf, hops onto the spring pad, launches to the lighthouse terrace
## and lights the beacon. Set auto_demo = false to play it with A/D (or arrows) and W/Space.

signal reached_beacon

const WALK_SPEED := 40.0
const AIR_SPEED := 46.0
const HOP_VELOCITY := -190.0
const LAUNCH_VELOCITY := -305.0
const GRAVITY := 460.0
const BEACON_X := 46.0
const LAND_SQUASH := 0.11     # weighted stationary landing squash (jump f6)
const LAND_RECOVER := 0.16    # stationary landing total (jump f7 elastic stand-up from 0.11..0.16 s)
const LAND_RUN_HOLD := 0.03   # brief 2-tick (~33 ms, <= 1 px) touchdown beat when movement is held
const AIR_BRAKE := 600.0      # smooth horizontal deceleration while airborne with movement released
const JUMP_BUFFER := 0.06     # short jump buffer so presses on or right before touchdown never drop
const WALK_FRAMES := 32       # 1 px world travel per frame (16 px per half-step -> 0 px planted boot drift)
const WALK_STOP_LEAD := 3     # walk phase (f3 / f19) whose planted leading sole [24..30] matches idle f0 pixel-for-pixel
const WALK_STOP_REAR := 13    # walk phase (f13 / f29) whose planted rear sole [14..20] matches idle f0 pixel-for-pixel
# Written by the asset sync from each animation's Celgrid Godot export.
const OFFSETS := {&"idle": Vector2(-24, -55), &"walk": Vector2(-24, -55), &"jump": Vector2(-24, -55)}

@export var auto_demo: bool = true

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

var _t := 0.0
var _stage := 0  # 0 idle, 1 walk to pad, 2 hop, 3 settle on pad, 4 launch, 5 walk to beacon, 6 watch it light, 7 walk to the edge, 8 done
var _stage_t := 0.0
var _was_on_floor := true
var _land_t := -1.0
var _jump_buf := 0.0
var _walk_active := false
var _walk_flip := true
var _walk_px := 0
var _last_walk_x := 0
var _settle_dir := 0.0
var _settle_locked := false


func _ready() -> void:
	floor_snap_length = 4.0
	anim.flip_h = true  # the art faces right; the route goes left
	_play("idle")


func _physics_process(delta: float) -> void:
	_t += delta
	_stage_t += delta
	if not is_on_floor():
		velocity.y += GRAVITY * delta

	var dir := 0.0
	if auto_demo:
		dir = _demo_step()
	else:
		dir = Input.get_axis("move_left", "move_right")
		if Input.is_action_just_pressed("jump"):
			_jump_buf = JUMP_BUFFER
		else:
			_jump_buf = maxf(0.0, _jump_buf - delta)
		if _jump_buf > 0.0 and is_on_floor():
			velocity.y = HOP_VELOCITY
			_jump_buf = 0.0

	var pre_pos_x := position.x
	var pre_x := int(floorf(position.x + 0.5))
	var moving := absf(dir) > 0.1
	var settling := false
	if moving or not is_on_floor() or velocity.y < 0.0 or not _walk_active:
		_settle_dir = 0.0
		_settle_locked = false
	elif not _is_walk_stop_phase(_walk_px):
		var chosen := _choose_settle_dir()
		if chosen != 0.0:
			settling = true
			dir = chosen
	else:
		_settle_dir = 0.0
		_settle_locked = false

	var speed := AIR_SPEED if not is_on_floor() else WALK_SPEED
	if moving or settling:
		velocity.x = dir * speed
		if moving:
			anim.flip_h = dir < 0.0
	elif is_on_floor():
		# Zero horizontal velocity immediately on grounded stops so stationary landings and idle never skid a pixel.
		velocity.x = 0.0
	else:
		velocity.x = move_toward(velocity.x, 0.0, AIR_BRAKE * delta)

	move_and_slide()
	if is_on_floor():
		position.y = roundf(position.y)  # the collision margin leaves the body 0.07 px up; feet stay on the deck pixel
		if settling and absf(position.x - pre_pos_x) < 0.01:
			settling = false
			_settle_dir = 0.0
			_settle_locked = false
			velocity.x = 0.0
		elif not moving and not settling:
			velocity.x = 0.0
		if not auto_demo and _jump_buf > 0.0:
			velocity.y = HOP_VELOCITY
			_jump_buf = 0.0
			_land_t = -1.0
	_update_anim(dir if (moving or settling) else 0.0, delta, pre_x)
	if settling and _is_walk_stop_phase(_walk_px):
		_settle_dir = 0.0
		_settle_locked = false
		velocity.x = 0.0


func _demo_step() -> float:
	match _stage:
		0:
			if _t > 1.2:
				_next()
		1:
			if position.x > 122.0:
				return -1.0
			_next()
			velocity.y = HOP_VELOCITY
			return -1.0
		2:
			if not is_on_floor():
				return -1.0 if position.x > 104.0 else 0.0
			if _stage_t > 0.1:
				_next()
		3:
			if _stage_t > 0.45:
				_next()
				velocity.y = LAUNCH_VELOCITY
		4:
			# Rise clear of the terrace edge before drifting left over it.
			if not is_on_floor():
				# Land in the clear gap between the lantern post and the pennant mast.
				return -1.0 if position.y < 150.0 and position.x > 82.0 else 0.0
			if _stage_t > 0.2:
				_next()
		5:
			if position.x > BEACON_X:
				return -1.0
			_next()
			reached_beacon.emit()
		6:
			if _stage_t > 1.6:
				_next()
		7:
			# Step out to the clearest stretch of the terrace (fewest posts and rails behind him) and face the harbour.
			if position.x < 74.0:
				return 1.0
			_next()
	return 0.0


func _next() -> void:
	_stage += 1
	_stage_t = 0.0


func _update_anim(dir: float, delta: float, pre_x: int) -> void:
	var on_floor := is_on_floor() and velocity.y >= 0.0
	var moving := absf(dir) > 0.1
	if not on_floor:
		_land_t = -1.0
		_walk_active = false
		# Jump art: 1 crouch, 2 rise, 3 apex, 4 tuck, 5 fall, 6 land, 7 stand.
		_play("jump")
		anim.pause()
		anim.frame = 2 if velocity.y < -120.0 else (3 if velocity.y < 0.0 else (4 if velocity.y < 140.0 else 5))
	elif not _was_on_floor:
		_land_t = 0.0
		_walk_active = false
		_play("jump")
		anim.pause()
		anim.frame = 6
	elif _land_t >= 0.0:
		_land_t += delta
		var limit := LAND_RUN_HOLD if moving else LAND_RECOVER
		if _land_t < limit:
			_walk_active = false
			_play("jump")
			anim.pause()
			anim.frame = 7 if (not moving and _land_t >= LAND_SQUASH) else 6
		else:
			_land_t = -1.0
			if moving:
				_step_walk_frame(pre_x)
			else:
				_walk_active = false
				_play("idle")
	elif moving:
		_step_walk_frame(pre_x)
	else:
		_walk_active = false
		_play("idle")
	_was_on_floor = on_floor


func _is_walk_stop_phase(frame_idx: int) -> bool:
	var p := frame_idx % 16
	return p == WALK_STOP_LEAD or p == WALK_STOP_REAR


func _can_settle_step(step_dir: float) -> bool:
	var blocked := test_move(global_transform, Vector2(step_dir * 1.5, 0.0))
	var has_floor := test_move(global_transform.translated(Vector2(step_dir * 2.0, 0.0)), Vector2(0.0, 4.0))
	return has_floor and not blocked


func _choose_settle_dir() -> float:
	# Settle onto the nearest idle-matching boot phase (f3 leading or f13 rear, <= 5 px on open ground),
	# or reverse cleanly away from a wall/ledge while keeping the planted boot pixel-locked.
	var facing := -1.0 if _walk_flip else 1.0
	if _settle_dir != 0.0:
		if _can_settle_step(_settle_dir):
			return _settle_dir
		if not _settle_locked and _can_settle_step(-_settle_dir):
			_settle_dir = -_settle_dir
			_settle_locked = true
			return _settle_dir
		_settle_dir = 0.0
		_settle_locked = false
		return 0.0

	var p := _walk_px % 16
	var fwd_dist := (WALK_STOP_LEAD - p) if p < WALK_STOP_LEAD else ((WALK_STOP_REAR - p) if p < WALK_STOP_REAR else (16 - p + WALK_STOP_LEAD))
	var back_dist := (p - WALK_STOP_REAR) if p > WALK_STOP_REAR else ((p - WALK_STOP_LEAD) if p > WALK_STOP_LEAD else (p + 16 - WALK_STOP_REAR))
	var can_fwd := _can_settle_step(facing)
	var can_back := _can_settle_step(-facing)
	if can_fwd and can_back:
		_settle_dir = facing if fwd_dist <= back_dist else -facing
	elif can_fwd:
		_settle_dir = facing
		_settle_locked = true
	elif can_back:
		_settle_dir = -facing
		_settle_locked = true
	else:
		_settle_dir = 0.0
	return _settle_dir


func _step_walk_frame(pre_x: int) -> void:
	# Advance the 1-px/frame walk cycle strictly with Godot's rendered integer X so planted boots never slide.
	var px := int(floorf(position.x + 0.5))
	var facing := -1 if anim.flip_h else 1
	if not _walk_active or anim.flip_h != _walk_flip:
		var signed_step := (px - pre_x) * facing
		_walk_active = true
		_walk_flip = anim.flip_h
		_walk_px = posmod(WALK_STOP_REAR + signed_step, WALK_FRAMES)
		_last_walk_x = px
	else:
		var signed_step := (px - _last_walk_x) * facing
		if signed_step != 0:
			_walk_px = posmod(_walk_px + signed_step, WALK_FRAMES)
			_last_walk_x = px
	_play("walk")
	anim.pause()
	anim.frame = _walk_px


func _play(name: StringName) -> void:
	# Each Celgrid export's own foot-baseline pivot (sprite.tscn offset); the sheet height is not the baseline.
	anim.offset = OFFSETS[name]
	if anim.animation != name or not anim.is_playing():
		anim.play(name)
