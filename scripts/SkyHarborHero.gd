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
# Written by the asset sync from each animation's Celgrid Godot export.
const OFFSETS := {&"idle": Vector2(-24, -55), &"walk": Vector2(-24, -55), &"jump": Vector2(-24, -55)}

@export var auto_demo: bool = true

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D

var _t := 0.0
var _stage := 0  # 0 idle, 1 walk to pad, 2 hop, 3 settle on pad, 4 launch, 5 walk to beacon, 6 watch it light, 7 walk to the edge, 8 done
var _stage_t := 0.0
var _was_on_floor := true
var _landing := 0.0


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
		if Input.is_action_just_pressed("jump") and is_on_floor():
			velocity.y = HOP_VELOCITY

	var speed := AIR_SPEED if not is_on_floor() else WALK_SPEED
	velocity.x = dir * speed if dir != 0.0 else move_toward(velocity.x, 0.0, 600.0 * delta)
	if dir != 0.0:
		anim.flip_h = dir < 0.0

	move_and_slide()
	if is_on_floor():
		position.y = roundf(position.y)  # the collision margin leaves the body 0.07 px up; feet stay on the deck pixel
	_update_anim(dir, delta)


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
			# Step out to the gap between the lantern post and the pennant mast, against open sky, and face the harbour.
			if position.x < 80.0:
				return 1.0
			_next()
	return 0.0


func _next() -> void:
	_stage += 1
	_stage_t = 0.0


func _update_anim(dir: float, delta: float) -> void:
	var on_floor := is_on_floor()
	if not on_floor:
		# Jump art: 1 crouch, 2 rise, 3 apex, 4 tuck, 5 fall, 6 land, 7 stand.
		_play("jump")
		anim.pause()
		anim.frame = 2 if velocity.y < -120.0 else (3 if velocity.y < 0.0 else (4 if velocity.y < 140.0 else 5))
	elif not _was_on_floor:
		_landing = 0.16
		_play("jump")
		anim.pause()
		anim.frame = 6
	elif _landing > 0.0:
		_landing -= delta
	elif absf(dir) > 0.1:
		_play("walk")
	else:
		_play("idle")
	_was_on_floor = on_floor


func _play(name: StringName) -> void:
	# Each Celgrid export's own foot-baseline pivot (sprite.tscn offset); the sheet height is not the baseline.
	anim.offset = OFFSETS[name]
	if anim.animation != name or not anim.is_playing():
		anim.play(name)
